import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../domain/models/account_model.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/accounts_view_model.dart';
import 'account_form_dialog.dart';

/// Compact bottom sheet to switch the active financial account or add/edit/delete accounts.
class AccountSelectorSheet extends ConsumerWidget {
  const AccountSelectorSheet({super.key});

  Future<void> _openCreateDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => const AccountFormDialog(),
    );
    if (saved == true) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.accountCreated)));
    }
  }

  Future<void> _openEditDialog(
    BuildContext context,
    AccountModel account,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => AccountFormDialog(existingAccount: account),
    );
    if (saved == true) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.accountUpdated)));
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    AccountModel account,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteAccount),
        content: Text(l10n.deleteAccountConfirm(account.name)),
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
          .read(activeAccountViewModelProvider.notifier)
          .deleteAccount(account.id);
      messenger.showSnackBar(SnackBar(content: Text(l10n.accountDeleted)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final accountsAsync = ref.watch(accountsWithSummaryProvider);
    final activeId = ref.watch(activeAccountViewModelProvider);
    final financialColors = context.financialColors;
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.manageAccounts,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  onPressed: () => _openCreateDialog(context),
                  icon: const Icon(Icons.add_rounded, size: 17),
                  label: Text(
                    l10n.addAccount,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Flexible(
              child: accountsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, _) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(err.toString()),
                ),
                data: (accounts) {
                  if (accounts.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: Text(l10n.noAccountsTitle)),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    itemCount: accounts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = accounts[index];
                      final isSelected = item.account.id == activeId;
                      final balanceText =
                          CurrencyFormatter.formatRupiah(item.balance);

                      return Card(
                        color: isSelected
                            ? theme.colorScheme.primaryContainer
                                .withValues(alpha: 0.4)
                            : null,
                        child: ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          leading: Icon(
                            isSelected
                                ? Icons.check_circle_rounded
                                : Icons.account_balance_wallet_outlined,
                            size: 20,
                            color: isSelected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          title: Text(
                            item.account.name,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${l10n.balance}: $balanceText • ${l10n.transactionsCount(item.transactionCount)}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: item.balance >= 0
                                  ? financialColors.balancePositive
                                  : financialColors.balanceNegative,
                            ),
                          ),
                          onTap: () async {
                            await ref
                                .read(activeAccountViewModelProvider.notifier)
                                .selectAccount(item.account.id);
                            if (context.mounted) {
                              Navigator.of(context).pop();
                            }
                          },
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: l10n.editAccount,
                                icon:
                                    const Icon(Icons.edit_outlined, size: 18),
                                onPressed: () =>
                                    _openEditDialog(context, item.account),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: l10n.deleteAccount,
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: theme.colorScheme.error,
                                ),
                                onPressed: () =>
                                    _confirmDelete(context, ref, item.account),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
