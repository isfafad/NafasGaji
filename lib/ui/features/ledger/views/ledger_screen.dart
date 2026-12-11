import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../domain/models/account_model.dart';
import '../../../../domain/models/category_model.dart';
import '../../../../domain/models/transaction_model.dart';
import '../../../../l10n/app_localizations.dart';
import '../../accounts/view_models/accounts_view_model.dart';
import '../../accounts/views/account_form_dialog.dart';
import '../../pdf_export/views/pdf_export_dialog.dart';
import '../../shell/widgets/account_header_pill.dart';
import '../../transactions/views/transaction_form_screen.dart';
import '../view_models/ledger_view_model.dart';
import 'widgets/ledger_table.dart';
import 'widgets/sticky_summary_bar.dart';
import 'widgets/transaction_detail_sheet.dart';

/// Home (Beranda) tab inside [MainShellScreen]:
/// - Clean AppBar with [AccountHeaderPill] & PDF export action
/// - Ledger table (`Tanggal | Uang Masuk | Uang Keluar`) taking main focus
/// - Soft-tinted Uang Masuk & Uang Keluar quick-action buttons in thumb zone
/// - Docked Summary Bar (`Total Uang Masuk | Total Uang Keluar | Saldo`)
class LedgerScreen extends ConsumerWidget {
  const LedgerScreen({super.key});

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
    final financialColors = context.financialColors;
    final theme = Theme.of(context);

    final activeAccount = activeAccountSummary?.account;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 14,
        title: activeAccount == null
            ? Text(l10n.appTitle)
            : AccountHeaderPill(account: activeAccount),
        actions: [
          if (activeAccount != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                tooltip: l10n.exportPdf,
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 21),
                onPressed: () => _openExportPdfDialog(context, activeAccount),
              ),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: theme.colorScheme.outlineVariant,
          ),
        ),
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
              // 1. 3-Column Table Card takes primary view immediately below AppBar
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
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
                    ),
                  ),
                ),
              ),

              // 2. Thumb-Zone Action Buttons: Uang Masuk & Uang Keluar
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: _QuickActionButton(
                        label: l10n.cashIn,
                        icon: Icons.arrow_downward_rounded,
                        backgroundColor: financialColors.cashInContainer,
                        foregroundColor: financialColors.onCashInContainer,
                        accentColor: financialColors.cashIn,
                        onTap: () => _openTransactionForm(
                          context,
                          account: activeAccount,
                          initialType: TransactionType.cashIn,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickActionButton(
                        label: l10n.cashOut,
                        icon: Icons.arrow_upward_rounded,
                        backgroundColor: financialColors.cashOutContainer,
                        foregroundColor: financialColors.onCashOutContainer,
                        accentColor: financialColors.cashOut,
                        onTap: () => _openTransactionForm(
                          context,
                          account: activeAccount,
                          initialType: TransactionType.cashOut,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 3. Docked Summary Bar right above Bottom Navigation
              StickySummaryBar(
                summary: summaryAsync.asData?.value ?? LedgerSummary.empty,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 14, color: accentColor),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: foregroundColor,
                  ),
                ),
              ),
            ],
          ),
        ),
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
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.account_balance_wallet_rounded,
                size: 38,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.noAccountsTitle,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.noAccountsSubtitle,
              style: TextStyle(
                fontSize: 13,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onCreateFirstAccount,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.createFirstAccount),
            ),
          ],
        ),
      ),
    );
  }
}
