import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/category_localizer.dart';
import '../../../../domain/models/category_model.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/categories_view_model.dart';
import 'category_form_dialog.dart';

/// Categories tab inside [MainShellScreen] using a direct [PageView] and a
/// lightweight 1:1 sliding pill bar for buttery-smooth horizontal swiping.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({
    super.key,
    this.initialType = TransactionType.cashOut,
  });

  final TransactionType initialType;

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialType == TransactionType.cashIn ? 0 : 1;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  TransactionType get _activeType =>
      _currentIndex == 0 ? TransactionType.cashIn : TransactionType.cashOut;

  void _animateToTab(int index) {
    if (_currentIndex == index) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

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
          preferredSize: const Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
            child: _SlidingCategoryTabBar(
              pageController: _pageController,
              initialPage: _currentIndex,
              cashInLabel: l10n.cashIn,
              cashOutLabel: l10n.cashOut,
              theme: theme,
              financialColors: financialColors,
              onSelectTab: _animateToTab,
            ),
          ),
        ),
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          _currentIndex = index;
        },
        children: const [
          RepaintBoundary(
            child: _CategoryListTab(
              key: PageStorageKey('categories_cash_in'),
              type: TransactionType.cashIn,
            ),
          ),
          RepaintBoundary(
            child: _CategoryListTab(
              key: PageStorageKey('categories_cash_out'),
              type: TransactionType.cashOut,
            ),
          ),
        ],
      ),
    );
  }
}

/// Zero-jank sliding pill segmented control driven directly by [PageController].
/// Unlike rebuilding a Material `TabBar` indicator per frame, this only updates an
/// [Align] + colors inside a [RepaintBoundary].
class _SlidingCategoryTabBar extends StatelessWidget {
  const _SlidingCategoryTabBar({
    required this.pageController,
    required this.initialPage,
    required this.cashInLabel,
    required this.cashOutLabel,
    required this.theme,
    required this.financialColors,
    required this.onSelectTab,
  });

  final PageController pageController;
  final int initialPage;
  final String cashInLabel;
  final String cashOutLabel;
  final ThemeData theme;
  final FinancialColors financialColors;
  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        height: 40,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: AnimatedBuilder(
          animation: pageController,
          builder: (context, _) {
            final page = pageController.hasClients
                ? (pageController.page ?? initialPage.toDouble())
                : initialPage.toDouble();
            final t = page.clamp(0.0, 1.0);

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
            final cashInTextColor = Color.lerp(
              financialColors.onCashInContainer,
              theme.colorScheme.onSurfaceVariant,
              t,
            )!;
            final cashOutTextColor = Color.lerp(
              theme.colorScheme.onSurfaceVariant,
              financialColors.onCashOutContainer,
              t,
            )!;

            return Stack(
              children: [
                // 1:1 GPU-smooth sliding pill indicator
                Align(
                  alignment: Alignment(t * 2 - 1, 0),
                  child: FractionallySizedBox(
                    widthFactor: 0.5,
                    heightFactor: 1.0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: pillBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: pillBorder),
                      ),
                    ),
                  ),
                ),
                // Static 2-column tap labels
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onSelectTab(0),
                        child: Center(
                          child: Text(
                            cashInLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight:
                                  t < 0.5 ? FontWeight.w700 : FontWeight.w500,
                              color: cashInTextColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onSelectTab(1),
                        child: Center(
                          child: Text(
                            cashOutLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight:
                                  t >= 0.5 ? FontWeight.w700 : FontWeight.w500,
                              color: cashOutTextColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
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
