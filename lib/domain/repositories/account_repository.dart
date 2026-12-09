import '../models/account_model.dart';

/// Abstract contract for financial account persistence.
///
/// Designed to be backend-agnostic so the local Drift implementation can later
/// be paired with or swapped for a MySQL/PostgreSQL-backed remote API.
abstract class AccountRepository {
  /// Watches all accounts with their computed Cash In, Cash Out, and Balance.
  Stream<List<AccountWithSummary>> watchAccountsWithSummary();

  /// Fetches a single account by local ID.
  Future<AccountModel?> getAccountById(int id);

  /// Creates a new account. If [initialBalance] > 0, automatically creates an
  /// opening Cash In transaction with [initialBalanceNote].
  Future<AccountModel> createAccount({
    required String name,
    int initialBalance = 0,
    String initialBalanceNote = 'Saldo Awal',
  });

  /// Renames an existing account.
  Future<void> updateAccount({
    required int id,
    required String name,
  });

  /// Deletes an account and all of its transactions atomically.
  Future<void> deleteAccount(int id);

  /// Checks whether an account name already exists (case-insensitive).
  Future<bool> accountNameExists(String name, {int? excludeId});
}
