import '../models/category_model.dart';
import '../models/transaction_model.dart';

/// Abstract contract for transaction persistence and ledger queries.
abstract class TransactionRepository {
  /// Watches all transactions (joined with Category) for [accountId], ordered
  /// newest date first.
  Stream<List<TransactionWithCategory>> watchTransactionsForAccount(
    int accountId,
  );

  /// Watches the aggregated Total Cash In, Total Cash Out, and Balance for [accountId].
  Stream<LedgerSummary> watchLedgerSummary(int accountId);

  /// Fetches transactions for [accountId], optionally filtered by inclusive
  /// [startDate] and [endDate] (date-only bounds).
  Future<List<TransactionWithCategory>> getTransactionsForAccount(
    int accountId, {
    DateTime? startDate,
    DateTime? endDate,
  });

  /// Inserts a new transaction and returns its generated local ID.
  Future<int> createTransaction({
    required int accountId,
    required int categoryId,
    required TransactionType type,
    required int amount,
    required DateTime date,
    required String notes,
  });

  /// Updates an existing transaction (supports changing type, category, amount, date, notes).
  Future<void> updateTransaction({
    required int id,
    required int categoryId,
    required TransactionType type,
    required int amount,
    required DateTime date,
    required String notes,
  });

  /// Permanently deletes a single transaction.
  Future<void> deleteTransaction(int id);
}
