import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/category_localizer.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/models/category_model.dart';
import '../../../../domain/models/transaction_model.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/widgets/smooth_date_picker_sheet.dart';
import '../../categories/view_models/categories_view_model.dart';
import '../../categories/views/category_form_dialog.dart';
import '../view_models/transaction_form_view_model.dart';

/// Compact, sleek unified Uang Masuk / Uang Keluar (Cash In / Cash Out) form
/// with a top segmented switch tab.
class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({
    super.key,
    required this.accountId,
    required this.accountName,
    this.initialType = TransactionType.cashIn,
    this.existingTransaction,
  });

  final int accountId;
  final String accountName;
  final TransactionType initialType;
  final TransactionWithCategory? existingTransaction;

  bool get isEditing => existingTransaction != null;

  @override
  ConsumerState<TransactionFormScreen> createState() =>
      _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final TabController _tabController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  final FocusNode _amountFocusNode = FocusNode();

  late TransactionType _activeType;
  late DateTime _selectedDate;
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTransaction;
    _activeType = existing?.transaction.type ?? widget.initialType;
    _selectedDate =
        existing?.transaction.date ?? DateFormatter.dateOnly(DateTime.now());
    _selectedCategoryId = existing?.category.id;

    _amountController = TextEditingController(
      text: existing != null
          ? CurrencyFormatter.formatDigits(existing.transaction.amount)
          : '',
    );
    _notesController = TextEditingController(
      text: existing?.transaction.notes ?? '',
    );

    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: _activeType == TransactionType.cashIn ? 0 : 1,
    );
    _tabController.addListener(_handleTabChanged);
  }

  void _handleTabChanged() {
    if (_tabController.indexIsChanging) return;
    final nextType = _tabController.index == 0
        ? TransactionType.cashIn
        : TransactionType.cashOut;
    if (nextType != _activeType) {
      setState(() {
        _activeType = nextType;
        _selectedCategoryId = null;
      });
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChanged);
    _tabController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    _amountFocusNode.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showSmoothDatePickerSheet(
      context: context,
      initialDate: _selectedDate,
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  void _shiftDate(int deltaDays) {
    setState(() {
      _selectedDate = DateFormatter.dateOnly(
        _selectedDate.add(Duration(days: deltaDays)),
      );
    });
  }

  void _setDate(DateTime date) {
    final normalized = DateFormatter.dateOnly(date);
    if (_selectedDate != normalized) {
      setState(() => _selectedDate = normalized);
    }
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _openAddCategoryDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final created = await showDialog<CategoryModel>(
      context: context,
      builder: (_) => CategoryFormDialog(type: _activeType),
    );
    if (created != null && mounted) {
      setState(() => _selectedCategoryId = created.id);
      messenger.showSnackBar(SnackBar(content: Text(l10n.categoryCreated)));
    }
  }

  Future<void> _save({required bool continueAfterSave}) async {
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final amount = CurrencyFormatter.parseRupiah(_amountController.text);
    final categoryId = _selectedCategoryId;

    if (amount == null || amount <= 0 || categoryId == null) return;

    final vm = ref.read(transactionFormViewModelProvider.notifier);

    if (widget.isEditing) {
      await vm.updateExistingTransaction(
        id: widget.existingTransaction!.transaction.id,
        categoryId: categoryId,
        type: _activeType,
        amount: amount,
        date: _selectedDate,
        notes: _notesController.text,
      );
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.transactionUpdated)));
        Navigator.of(context).pop(true);
      }
      return;
    }

    await vm.saveNewTransaction(
      accountId: widget.accountId,
      categoryId: categoryId,
      type: _activeType,
      amount: amount,
      date: _selectedDate,
      notes: _notesController.text,
    );

    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(l10n.transactionSaved)));

    if (continueAfterSave) {
      _amountController.clear();
      _notesController.clear();
      _amountFocusNode.requestFocus();
    } else {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _confirmDelete() async {
    final existing = widget.existingTransaction;
    if (existing == null) return;

    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.deleteTransactionConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref
          .read(transactionFormViewModelProvider.notifier)
          .deleteTransaction(existing.transaction.id);
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.transactionDeleted)));
        Navigator.of(context).pop(true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final financialColors = context.financialColors;
    final theme = Theme.of(context);
    final isSaving = ref.watch(transactionFormViewModelProvider);
    final categoriesAsync = ref.watch(categoriesByTypeProvider(_activeType));

    final isCashIn = _activeType == TransactionType.cashIn;
    final accentColor =
        isCashIn ? financialColors.cashIn : financialColors.cashOut;
    final onAccentColor =
        isCashIn ? financialColors.onCashIn : financialColors.onCashOut;
    final accentContainer = isCashIn
        ? financialColors.cashInContainer
        : financialColors.cashOutContainer;
    final onAccentContainer = isCashIn
        ? financialColors.onCashInContainer
        : financialColors.onCashOutContainer;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 4,
        title: Row(
          children: [
            Flexible(
              child: Text(
                widget.isEditing ? l10n.editTransaction : l10n.addTransaction,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Text(
                widget.accountName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (widget.isEditing)
            IconButton(
              tooltip: l10n.delete,
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 20,
                color: theme.colorScheme.error,
              ),
              onPressed: isSaving ? null : _confirmDelete,
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Compact Switch Tab: Uang Masuk | Uang Keluar (clearly outlined in Light & Dark)
                    Container(
                      height: 40,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicatorSize: TabBarIndicatorSize.tab,
                        dividerColor: Colors.transparent,
                        splashBorderRadius: BorderRadius.circular(8),
                        indicator: BoxDecoration(
                          color: accentContainer,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.7),
                          ),
                        ),
                        labelColor: onAccentContainer,
                        unselectedLabelColor:
                            theme.colorScheme.onSurfaceVariant,
                        labelStyle: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                        unselectedLabelStyle: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                        tabs: [
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.add_rounded, size: 16),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    l10n.cashIn,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.remove_rounded, size: 16),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    l10n.cashOut,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 1. Tanggal (Inline Kemarin/Hari Ini shortcuts + < > steppers + smooth bottom-sheet calendar)
                    Builder(
                      builder: (context) {
                        final today = DateFormatter.dateOnly(DateTime.now());
                        final yesterday =
                            today.subtract(const Duration(days: 1));
                        final isToday = _isSameDay(_selectedDate, today);
                        final isYesterday =
                            _isSameDay(_selectedDate, yesterday);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(child: _FieldLabel(text: l10n.date)),
                                _MiniDateChip(
                                  label: l10n.yesterday,
                                  selected: isYesterday,
                                  onTap: () => _setDate(yesterday),
                                ),
                                const SizedBox(width: 6),
                                _MiniDateChip(
                                  label: l10n.today,
                                  selected: isToday,
                                  onTap: () => _setDate(today),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Container(
                              height: 40,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: theme.colorScheme.outlineVariant,
                                ),
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 36,
                                      minHeight: 38,
                                    ),
                                    icon: Icon(
                                      Icons.chevron_left_rounded,
                                      size: 20,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    onPressed: () => _shiftDate(-1),
                                  ),
                                  Expanded(
                                    child: InkWell(
                                      onTap: _pickDate,
                                      borderRadius: BorderRadius.circular(8),
                                      child: SizedBox(
                                        height: 38,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.calendar_today_outlined,
                                              size: 15,
                                              color: theme.colorScheme.primary,
                                            ),
                                            const SizedBox(width: 7),
                                            Flexible(
                                              child: Text(
                                                DateFormatter.formatFullDate(
                                                  _selectedDate,
                                                  localeCode,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 36,
                                      minHeight: 38,
                                    ),
                                    icon: Icon(
                                      Icons.chevron_right_rounded,
                                      size: 20,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    onPressed: () => _shiftDate(1),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // 2. Total Uang (Proportional, crisp Rupiah input)
                    _FieldLabel(text: l10n.amount),
                    const SizedBox(height: 5),
                    TextFormField(
                      controller: _amountController,
                      focusNode: _amountFocusNode,
                      keyboardType: TextInputType.number,
                      inputFormatters: const [RupiahInputFormatter()],
                      textInputAction: TextInputAction.next,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.amountHint,
                        fillColor: theme.colorScheme.surfaceContainerLow,
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(left: 12, right: 6),
                          child: Text(
                            'Rp.',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: accentColor,
                            ),
                          ),
                        ),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 0,
                          minHeight: 0,
                        ),
                      ),
                      validator: (value) {
                        final parsed =
                            CurrencyFormatter.parseRupiah(value ?? '');
                        if (parsed == null) return l10n.amountRequired;
                        if (parsed <= 0) return l10n.amountMustBePositive;
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // 3. Kategori + Inline "+ Tambah" link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _FieldLabel(text: l10n.category),
                        InkWell(
                          onTap: isSaving ? null : _openAddCategoryDialog,
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add_rounded,
                                  size: 15,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  l10n.addCategoryShort,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    categoriesAsync.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (err, _) => Text(err.toString()),
                      data: (categories) {
                        final validIds = categories.map((c) => c.id).toSet();
                        if (_selectedCategoryId == null ||
                            !validIds.contains(_selectedCategoryId)) {
                          if (categories.isNotEmpty) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted &&
                                  (_selectedCategoryId == null ||
                                      !validIds
                                          .contains(_selectedCategoryId))) {
                                setState(() {
                                  _selectedCategoryId = categories.first.id;
                                });
                              }
                            });
                          }
                        }

                        final currentVal = validIds.contains(_selectedCategoryId)
                            ? _selectedCategoryId
                            : (categories.isNotEmpty
                                ? categories.first.id
                                : null);

                        return DropdownButtonFormField<int>(
                          initialValue: currentVal,
                          isExpanded: true,
                          isDense: true,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: theme.colorScheme.onSurface,
                          ),
                          decoration: InputDecoration(
                            fillColor: theme.colorScheme.surfaceContainerLow,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                          ),
                          items: categories.map((cat) {
                            final label = CategoryLocalizer.displayName(
                              cat.name,
                              localeCode,
                            );
                            return DropdownMenuItem<int>(
                              value: cat.id,
                              child: Row(
                                children: [
                                  Container(
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: Color(cat.colorValue),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      label,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => _selectedCategoryId = value);
                          },
                          validator: (value) {
                            if (value == null) return l10n.categoryRequired;
                            return null;
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // 4. Catatan (Compact 1-2 lines, no character counter bloat)
                    _FieldLabel(text: l10n.notesOptional),
                    const SizedBox(height: 5),
                    TextFormField(
                      controller: _notesController,
                      minLines: 1,
                      maxLines: 2,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(250),
                      ],
                      textCapitalization: TextCapitalization.sentences,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: l10n.notesHint,
                        fillColor: theme.colorScheme.surfaceContainerLow,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 5. Action Buttons
                    if (widget.isEditing)
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: onAccentColor,
                        ),
                        onPressed: isSaving
                            ? null
                            : () => _save(continueAfterSave: false),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: Text(l10n.saveChanges),
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: isSaving
                                  ? null
                                  : () => _save(continueAfterSave: true),
                              child: Text(
                                l10n.saveAndContinue,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12.5),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: accentColor,
                                foregroundColor: onAccentColor,
                              ),
                              onPressed: isSaving
                                  ? null
                                  : () => _save(continueAfterSave: false),
                              child: Text(
                                l10n.saveAndExit,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _MiniDateChip extends StatelessWidget {
  const _MiniDateChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? theme.colorScheme.primary.withValues(alpha: 0.5)
                  : theme.colorScheme.outlineVariant,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected
                  ? theme.colorScheme.onPrimaryContainer
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
