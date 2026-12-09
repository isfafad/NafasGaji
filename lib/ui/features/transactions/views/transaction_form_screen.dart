import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/models/category_model.dart';
import '../../../../domain/models/transaction_model.dart';
import '../../../../l10n/app_localizations.dart';
import '../../categories/view_models/categories_view_model.dart';
import '../../categories/views/category_form_dialog.dart';
import '../view_models/transaction_form_view_model.dart';

/// Unified Cash In / Cash Out form with a top switch tab.
///
/// - Create mode: provides both **Save & Continue** (keeps form open and clears
///   amount/notes for rapid entry) and **Save & Exit** (returns to ledger).
/// - Edit mode: pre-populates all fields of [existingTransaction] and provides
///   **Save Changes** and **Delete**.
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
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDate = DateFormatter.dateOnly(picked));
    }
  }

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

    final accentColor = _activeType == TransactionType.cashIn
        ? financialColors.cashIn
        : financialColors.cashOut;
    final onAccentColor = _activeType == TransactionType.cashIn
        ? financialColors.onCashIn
        : financialColors.onCashOut;
    final accentContainer = _activeType == TransactionType.cashIn
        ? financialColors.cashInContainer
        : financialColors.cashOutContainer;
    final onAccentContainer = _activeType == TransactionType.cashIn
        ? financialColors.onCashInContainer
        : financialColors.onCashOutContainer;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.isEditing ? l10n.editTransaction : l10n.addTransaction,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              widget.accountName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          if (widget.isEditing)
            IconButton(
              tooltip: l10n.delete,
              icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
              onPressed: isSaving ? null : _confirmDelete,
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(58),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: accentContainer,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: accentColor, width: 1.5),
                ),
                labelColor: onAccentContainer,
                unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_circle_outline, size: 18),
                        const SizedBox(width: 6),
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
                        const Icon(Icons.remove_circle_outline, size: 18),
                        const SizedBox(width: 6),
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
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Date Field
                Semantics(
                  button: true,
                  excludeSemantics: true,
                  label:
                      '${l10n.date}: ${DateFormatter.formatFullDate(_selectedDate, localeCode)}',
                  child: InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.date,
                        prefixIcon: const Icon(Icons.calendar_today_outlined),
                        suffixIcon: const Icon(Icons.arrow_drop_down),
                      ),
                      child: Text(
                        DateFormatter.formatFullDate(_selectedDate, localeCode),
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 2. Amount Field
                TextFormField(
                  controller: _amountController,
                  focusNode: _amountFocusNode,
                  keyboardType: TextInputType.number,
                  inputFormatters: const [RupiahInputFormatter()],
                  textInputAction: TextInputAction.next,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.amount,
                    hintText: l10n.amountHint,
                    prefixText: 'Rp.',
                    prefixStyle: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                    prefixIcon: Icon(
                      _activeType == TransactionType.cashIn
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded,
                      color: accentColor,
                    ),
                  ),
                  validator: (value) {
                    final parsed = CurrencyFormatter.parseRupiah(value ?? '');
                    if (parsed == null) return l10n.amountRequired;
                    if (parsed <= 0) return l10n.amountMustBePositive;
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // 3. Category Selector + Quick Add Manual Category button
                categoriesAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (err, _) => Text(err.toString()),
                  data: (categories) {
                    // Auto-pick first valid category if none selected yet or type switched.
                    final validIds = categories.map((c) => c.id).toSet();
                    if (_selectedCategoryId == null ||
                        !validIds.contains(_selectedCategoryId)) {
                      if (categories.isNotEmpty) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted &&
                              (_selectedCategoryId == null ||
                                  !validIds.contains(_selectedCategoryId))) {
                            setState(() {
                              _selectedCategoryId = categories.first.id;
                            });
                          }
                        });
                      }
                    }

                    final currentVal = validIds.contains(_selectedCategoryId)
                        ? _selectedCategoryId
                        : (categories.isNotEmpty ? categories.first.id : null);

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: currentVal,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: l10n.category,
                              prefixIcon: const Icon(Icons.category_outlined),
                            ),
                            items: categories.map((cat) {
                              return DropdownMenuItem<int>(
                                value: cat.id,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: Color(cat.colorValue),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: Text(
                                        cat.name,
                                        overflow: TextOverflow.ellipsis,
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
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 56,
                          width: 56,
                          child: IconButton.outlined(
                            tooltip: l10n.addCategory,
                            onPressed: isSaving ? null : _openAddCategoryDialog,
                            icon: const Icon(Icons.add),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),

                // 4. Notes Field
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  maxLength: 250,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.notes,
                    hintText: l10n.notesHint,
                    alignLabelWithHint: true,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 42),
                      child: Icon(Icons.notes_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // 5. Action Buttons
                if (widget.isEditing) ...[
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: onAccentColor,
                    ),
                    onPressed:
                        isSaving ? null : () => _save(continueAfterSave: false),
                    icon: const Icon(Icons.check_rounded),
                    label: Text(l10n.saveChanges),
                  ),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isSaving
                              ? null
                              : () => _save(continueAfterSave: true),
                          icon: const Icon(Icons.add_task_rounded),
                          label: Text(
                            l10n.saveAndContinue,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: accentColor,
                            foregroundColor: onAccentColor,
                          ),
                          onPressed: isSaving
                              ? null
                              : () => _save(continueAfterSave: false),
                          icon: const Icon(Icons.save_rounded),
                          label: Text(
                            l10n.saveAndExit,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
