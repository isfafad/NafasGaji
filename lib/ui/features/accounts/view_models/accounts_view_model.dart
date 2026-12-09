import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../domain/models/account_model.dart';

/// Stream of all financial accounts paired with their live Cash In/Out/Balance summary.
final accountsWithSummaryProvider = StreamProvider<List<AccountWithSummary>>(
  (ref) => ref.watch(accountRepositoryProvider).watchAccountsWithSummary(),
);

/// ViewModel managing the currently selected financial account and CRUD actions.
class ActiveAccountViewModel extends Notifier<int?> {
  @override
  int? build() {
    final prefs = ref.watch(preferencesServiceProvider);
    final persistedId = prefs.getSelectedAccountId();
    final accountsAsync = ref.watch(accountsWithSummaryProvider);

    return accountsAsync.when(
      data: (accounts) {
        if (accounts.isEmpty) return null;
        if (persistedId != null &&
            accounts.any((a) => a.account.id == persistedId)) {
          return persistedId;
        }
        return accounts.first.account.id;
      },
      loading: () => persistedId,
      error: (_, _) => persistedId,
    );
  }

  Future<void> selectAccount(int accountId) async {
    state = accountId;
    await ref.read(preferencesServiceProvider).setSelectedAccountId(accountId);
  }

  Future<AccountModel> createAccount({
    required String name,
    int initialBalance = 0,
    required String initialBalanceNote,
  }) async {
    final repo = ref.read(accountRepositoryProvider);
    final created = await repo.createAccount(
      name: name,
      initialBalance: initialBalance,
      initialBalanceNote: initialBalanceNote,
    );
    await selectAccount(created.id);
    return created;
  }

  Future<void> updateAccount({
    required int id,
    required String name,
  }) async {
    await ref.read(accountRepositoryProvider).updateAccount(id: id, name: name);
  }

  Future<void> deleteAccount(int id) async {
    await ref.read(accountRepositoryProvider).deleteAccount(id);
    if (state == id) {
      await ref.read(preferencesServiceProvider).setSelectedAccountId(null);
      state = null;
    }
  }

  Future<bool> isNameTaken(String name, {int? excludeId}) {
    return ref
        .read(accountRepositoryProvider)
        .accountNameExists(name, excludeId: excludeId);
  }
}

final activeAccountViewModelProvider =
    NotifierProvider<ActiveAccountViewModel, int?>(
  ActiveAccountViewModel.new,
);

/// Convenience derived provider resolving the active [AccountWithSummary].
final activeAccountSummaryProvider = Provider<AccountWithSummary?>((ref) {
  final activeId = ref.watch(activeAccountViewModelProvider);
  final accounts = ref.watch(accountsWithSummaryProvider).asData?.value;
  if (accounts == null || accounts.isEmpty) return null;
  if (activeId == null) return accounts.first;
  for (final item in accounts) {
    if (item.account.id == activeId) return item;
  }
  return accounts.first;
});
