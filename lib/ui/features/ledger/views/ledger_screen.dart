import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../domain/models/account_model.dart';
import '../../../../domain/models/category_model.dart';
import '../../../../domain/models/transaction_model.dart';
import '../../../../l10n/app_localizations.dart';
import '../../accounts/view_models/accounts_view_model.dart';
import '../../accounts/views/account_form_dialog.dart';
import '../../accounts/views/account_selector_sheet.dart';
import '../../charts/views/chart_screen.dart';
import '../../pdf_export/views/pdf_export_dialog.dart';
import '../../settings/view_models/settings_view_model.dart';
import '../../settings/views/settings_screen.dart';
import '../../transactions/views/transaction_form_screen.dart';
import '../view_models/ledger_view_model.dart';
import 'widgets/ledger_table.dart';
import 'widgets/sticky_summary_bar.dart';
import 'widgets/transaction_detail_sheet.dart';

/// Main dashboard screen displaying the selected Account's Cash In / Cash Out
/// buttons, Date | Cash In | Cash Out table, and pinned bottom Summary Bar.
class LedgerScreen extends ConsumerWidget {
  const LedgerScreen({super.key});

  Future<void> _openAccountSelector(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AccountSelectorSheet(),
    );
  }

  Future<void> _openCreateFirstAccount(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => const AccountFormDialog(),
    );
    if (created == true) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.accountCreated)));
    }
  }

  Future<void> _openTransactionForm(
    BuildContext context, {
    required AccountModel account,
    required TransactionType initialType,
    TransactionWithCategory? existing,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransactionFormScreen(
          accountId: account.id,
          accountName: account.name,
          initialType: initialType,
          existingTransaction: existing,
        ),
      ),
    );
  }

  Future<void> _openTransactionDetail(
    BuildContext context,
    WidgetRef ref, {
    required AccountModel account,
    required TransactionWithCategory item,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => TransactionDetailSheet(
        item: item,
        onEdit: () {
          Navigator.of(sheetContext).pop();
          _openTransactionForm(
            context,
            account: account,
            initialType: item.transaction.type,
            existing: item,
          );
        },
        onDelete: () async {
          Navigator.of(sheetContext).pop();
          await _confirmDeleteTransaction(context, ref, item.transaction.id);
        },
      ),
    );
  }

  Future<void> _confirmDeleteTransaction(
    BuildContext context,
    WidgetRef ref,
    int transactionId,
  ) async {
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
          .read(ledgerViewModelProvider.notifier)
          .deleteTransaction(transactionId);
      messenger.showSnackBar(SnackBar(content: Text(l10n.transactionDeleted)));
    }
  }

  Future<void> _openExportPdfDialog(
    BuildContext context,
    AccountModel account,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (_) => PdfExportDialog(account: account),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final accountsAsync = ref.watch(accountsWithSummaryProvider);
    final activeAccountSummary = ref.watch(activeAccountSummaryProvider);
    final transactionsAsync = ref.watch(activeAccountTransactionsProvider);
    final summaryAsync = ref.watch(activeLedgerSummaryProvider);
    final settings = ref.watch(settingsViewModelProvider);
    final financialColors = context.financialColors;
    final theme = Theme.of(context);

    final activeAccount = activeAccountSummary?.account;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: activeAccount == null
            ? Text(
                l10n.appTitle,
                style: const TextStyle(fontWeight: FontWeight.bold),
              )
            : Semantics(
                button: true,
                excludeSemantics: true,
                label: l10n.semanticsAccountSelector(activeAccount.name),
                child: InkWell(
                  onTap: () => _openAccountSelector(context),
                  borderRadius: BorderRadius.circular(10),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.account_balance_wallet_rounded,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              activeAccount.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.keyboard_arrow_down_rounded),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
        actions: [
          if (activeAccount != null) ...[
            IconButton(
              tooltip: l10n.charts,
              icon: const Icon(Icons.pie_chart_outline_rounded),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ChartScreen(),
                  ),
                );
              },
            ),
            IconButton(
              tooltip: l10n.exportPdf,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onPressed: () => _openExportPdfDialog(context, activeAccount),
            ),
          ],
          IconButton(
            tooltip: settings.isDarkMode ? l10n.lightMode : l10n.darkMode,
            icon: Icon(
              settings.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: () {
              ref.read(settingsViewModelProvider.notifier).toggleTheme();
            },
          ),
          IconButton(
            tooltip: l10n.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: accountsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (accounts) {
          if (accounts.isEmpty || activeAccount == null) {
            return _NoAccountsEmptyState(
              onCreateFirstAccount: () => _openCreateFirstAccount(context),
            );
          }

          return Column(
            children: [
              // Primary Action Buttons: Cash In & Cash Out
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: financialColors.cashIn,
                          foregroundColor: financialColors.onCashIn,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => _openTransactionForm(
                          context,
                          account: activeAccount,
                          initialType: TransactionType.cashIn,
                        ),
                        icon: const Icon(Icons.add_circle_outline),
                        label: Text(
                          l10n.cashIn,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: financialColors.cashOut,
                          foregroundColor: financialColors.onCashOut,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => _openTransactionForm(
                          context,
                          account: activeAccount,
                          initialType: TransactionType.cashOut,
                        ),
                        icon: const Icon(Icons.remove_circle_outline),
                        label: Text(
                          l10n.cashOut,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Date | Cash In | Cash Out Table
              Expanded(
                child: transactionsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text(err.toString())),
                  data: (transactions) => LedgerTable(
                    transactions: transactions,
                    onTapTransaction: (item) => _openTransactionDetail(
                      context,
                      ref,
                      account: activeAccount,
                      item: item,
                    ),
                    onEditTransaction: (item) => _openTransactionForm(
                      context,
                      account: activeAccount,
                      initialType: item.transaction.type,
                      existing: item,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: activeAccount == null
          ? null
          : StickySummaryBar(
              summary: summaryAsync.asData?.value ?? LedgerSummary.empty,
            ),
    );
  }
}

class _NoAccountsEmptyState extends StatelessWidget {
  const _NoAccountsEmptyState({
    required this.onCreateFirstAccount,
  });

  final VoidCallback onCreateFirstAccount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.account_balance_wallet_rounded,
                size: 48,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.noAccountsTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.noAccountsSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onCreateFirstAccount,
              icon: const Icon(Icons.add),
              label: Text(l10n.createFirstAccount),
            ),
          ],
        ),
      ),
    );
  }
}
