import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/category_localizer.dart';
import '../../../../domain/models/category_model.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/categories_view_model.dart';
import 'category_form_dialog.dart';

/// Categories tab inside [MainShellScreen] with smooth animated pill-tab
/// switching and persistent scroll/stream state per tab.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({
    super.key,
    this.initialType = TransactionType.cashOut,
  });

  final TransactionType initialType;

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialType == TransactionType.cashIn ? 0 : 1,
      animationDuration: const Duration(milliseconds: 280),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  TransactionType get _activeType =>
      _tabController.index == 0 ? TransactionType.cashIn : TransactionType.cashOut;

  Future<void> _addCategory() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final created = await showDialog<CategoryModel>(
      context: context,
      builder: (_) => CategoryFormDialog(type: _activeType),
    );
    if (created != null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.categoryCreated)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final financialColors = context.financialColors;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Text(l10n.manageCategories),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 34),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
              ),
              onPressed: _addCategory,
              icon: const Icon(Icons.add_rounded, size: 17),
              label: Text(
                l10n.addCategoryShort,
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(54),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 2, 12, 10),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: AnimatedBuilder(
              animation: _tabController.animation ?? _tabController,
              builder: (context, _) {
                final t = (_tabController.animation?.value ??
                        _tabController.index.toDouble())
                    .clamp(0.0, 1.0);
                final pillBg = Color.lerp(
                  financialColors.cashInContainer,
                  financialColors.cashOutContainer,
                  t,
                )!;
                final pillBorder = Color.lerp(
                  financialColors.cashIn.withValues(alpha: 0.45),
                  financialColors.cashOut.withValues(alpha: 0.45),
                  t,
                )!;
                final labelColor = Color.lerp(
                  financialColors.onCashInContainer,
                  financialColors.onCashOutContainer,
                  t,
                )!;

                return Container(
                  height: 40,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    splashBorderRadius: BorderRadius.circular(8),
                    indicator: BoxDecoration(
                      color: pillBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: pillBorder),
                    ),
                    labelColor: labelColor,
                    unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                    labelStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: [
                      Tab(text: l10n.cashIn),
                      Tab(text: l10n.cashOut),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        physics: const BouncingScrollPhysics(
          parent: PageScrollPhysics(),
        ),
        children: const [
          _CategoryListTab(
            key: PageStorageKey('categories_cash_in'),
            type: TransactionType.cashIn,
          ),
          _CategoryListTab(
            key: PageStorageKey('categories_cash_out'),
            type: TransactionType.cashOut,
          ),
        ],
      ),
    );
  }
}

class _CategoryListTab extends ConsumerStatefulWidget {
  const _CategoryListTab({
    super.key,
    required this.type,
  });

  final TransactionType type;

  @override
  ConsumerState<_CategoryListTab> createState() => _CategoryListTabState();
}

class _CategoryListTabState extends ConsumerState<_CategoryListTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  Future<void> _editCategory(
    BuildContext context,
    CategoryModel category,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final updated = await showDialog<CategoryModel>(
      context: context,
      builder: (_) => CategoryFormDialog(
        type: widget.type,
        existingCategory: category,
      ),
    );
    if (updated != null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.categoryUpdated)));
    }
  }

  Future<void> _deleteCategory(
    BuildContext context,
    CategoryModel category,
    String displayName,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteCategory),
        content: Text(l10n.deleteCategoryConfirm(displayName)),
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
          .read(categoriesViewModelProvider.notifier)
          .deleteCategory(category.id);
      messenger.showSnackBar(SnackBar(content: Text(l10n.categoryDeleted)));
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final categoriesAsync = ref.watch(categoriesByTypeProvider(widget.type));
    final theme = Theme.of(context);

    return categoriesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text(err.toString())),
      data: (categories) {
        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: categories.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final category = categories[index];
            final swatchColor = Color(category.colorValue);
            final displayName =
                CategoryLocalizer.displayName(category.name, localeCode);

            return Card(
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 2,
                ),
                leading: CircleAvatar(
                  backgroundColor: swatchColor,
                  radius: 14,
                  child: Icon(
                    Icons.label_rounded,
                    color: foregroundForColor(swatchColor),
                    size: 14,
                  ),
                ),
                title: Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: category.isSystemFallback
                    ? Text(
                        l10n.systemFallbackCategory,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    : null,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: l10n.editCategory,
                      icon: const Icon(Icons.edit_outlined, size: 19),
                      onPressed: () => _editCategory(context, category),
                    ),
                    if (!category.isSystemFallback)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: l10n.deleteCategory,
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          size: 19,
                          color: theme.colorScheme.error,
                        ),
                        onPressed: () => _deleteCategory(
                          context,
                          category,
                          displayName,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
