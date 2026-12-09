import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../domain/models/category_model.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/categories_view_model.dart';
import 'category_form_dialog.dart';

/// Screen to view, add, rename/recolor, and safely delete Cash In / Cash Out categories.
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.manageCategories),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              icon: const Icon(Icons.arrow_downward_rounded),
              text: l10n.cashIn,
            ),
            Tab(
              icon: const Icon(Icons.arrow_upward_rounded),
              text: l10n.cashOut,
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _CategoryListTab(type: TransactionType.cashIn),
          _CategoryListTab(type: TransactionType.cashOut),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCategory,
        icon: const Icon(Icons.add),
        label: Text(l10n.addCategory),
      ),
    );
  }
}

class _CategoryListTab extends ConsumerWidget {
  const _CategoryListTab({required this.type});

  final TransactionType type;

  Future<void> _editCategory(
    BuildContext context,
    CategoryModel category,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final updated = await showDialog<CategoryModel>(
      context: context,
      builder: (_) => CategoryFormDialog(
        type: type,
        existingCategory: category,
      ),
    );
    if (updated != null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.categoryUpdated)));
    }
  }

  Future<void> _deleteCategory(
    BuildContext context,
    WidgetRef ref,
    CategoryModel category,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteCategory),
        content: Text(l10n.deleteCategoryConfirm(category.name)),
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
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final categoriesAsync = ref.watch(categoriesByTypeProvider(type));
    final theme = Theme.of(context);

    return categoriesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text(err.toString())),
      data: (categories) {
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          itemCount: categories.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final category = categories[index];
            final swatchColor = Color(category.colorValue);
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: swatchColor,
                  radius: 16,
                  child: Icon(
                    Icons.label,
                    color: foregroundForColor(swatchColor),
                    size: 16,
                  ),
                ),
                title: Text(
                  category.name,
                  style: theme.textTheme.titleMedium,
                ),
                subtitle: category.isSystemFallback
                    ? Text(
                        l10n.systemFallbackCategory,
                        style: theme.textTheme.bodySmall,
                      )
                    : null,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: '${l10n.editCategory}: ${category.name}',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _editCategory(context, category),
                    ),
                    if (!category.isSystemFallback)
                      IconButton(
                        tooltip: '${l10n.deleteCategory}: ${category.name}',
                        icon: Icon(
                          Icons.delete_outline,
                          color: theme.colorScheme.error,
                        ),
                        onPressed: () =>
                            _deleteCategory(context, ref, category),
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
