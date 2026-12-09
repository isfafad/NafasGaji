import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../domain/models/transaction_model.dart';
import '../../accounts/view_models/accounts_view_model.dart';

/// Reactive stream of transactions for the currently active account.
final activeAccountTransactionsProvider =
    StreamProvider<List<TransactionWithCategory>>((ref) {
  final activeAccount = ref.watch(activeAccountSummaryProvider);
  if (activeAccount == null) {
    return Stream.value(const <TransactionWithCategory>[]);
  }
  return ref
      .watch(transactionRepositoryProvider)
      .watchTransactionsForAccount(activeAccount.account.id);
});

/// Reactive stream of Total Cash In, Total Cash Out, and Balance for the active account.
final activeLedgerSummaryProvider = StreamProvider<LedgerSummary>((ref) {
  final activeAccount = ref.watch(activeAccountSummaryProvider);
  if (activeAccount == null) {
    return Stream.value(LedgerSummary.empty);
  }
  return ref
      .watch(transactionRepositoryProvider)
      .watchLedgerSummary(activeAccount.account.id);
});

/// ViewModel handling ledger commands (such as deleting a transaction).
class LedgerViewModel extends Notifier<void> {
  @override
  void build() {}

  Future<void> deleteTransaction(int transactionId) async {
    await ref
        .read(transactionRepositoryProvider)
        .deleteTransaction(transactionId);
  }
}

final ledgerViewModelProvider = NotifierProvider<LedgerViewModel, void>(
  LedgerViewModel.new,
);
