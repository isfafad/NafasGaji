import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/date_formatter.dart';
import '../../domain/models/category_model.dart';
import '../../domain/models/transaction_model.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../local/app_database.dart';

/// Local Drift implementation of [TransactionRepository].
class DriftTransactionRepository implements TransactionRepository {
  DriftTransactionRepository({
    required AppDatabase db,
    Uuid? uuid,
  })  : _db = db,
        _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  @override
  Stream<List<TransactionWithCategory>> watchTransactionsForAccount(
    int accountId,
  ) {
    final query = _db.select(_db.transactions).join([
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.transactions.categoryId),
      ),
    ])
      ..where(_db.transactions.accountId.equals(accountId))
      ..orderBy([
        OrderingTerm.desc(_db.transactions.date),
        OrderingTerm.desc(_db.transactions.id),
      ]);

    return query.watch().map((rows) => rows.map(_mapJoinedRow).toList());
  }

  @override
  Stream<LedgerSummary> watchLedgerSummary(int accountId) {
    final query = _db.customSelect(
      '''
      SELECT
        COALESCE(SUM(CASE WHEN type = 'cash_in' THEN amount ELSE 0 END), 0) AS total_cash_in,
        COALESCE(SUM(CASE WHEN type = 'cash_out' THEN amount ELSE 0 END), 0) AS total_cash_out
      FROM transactions
      WHERE account_id = ?
      ''',
      variables: [Variable.withInt(accountId)],
      readsFrom: {_db.transactions},
    );

    return query.watchSingle().map(
          (row) => LedgerSummary(
            totalCashIn: row.read<int>('total_cash_in'),
            totalCashOut: row.read<int>('total_cash_out'),
          ),
        );
  }

  @override
  Future<List<TransactionWithCategory>> getTransactionsForAccount(
    int accountId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final query = _db.select(_db.transactions).join([
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.transactions.categoryId),
      ),
    ])
      ..where(_db.transactions.accountId.equals(accountId));

    if (startDate != null) {
      final start = DateFormatter.dateOnly(startDate);
      query.where(_db.transactions.date.isBiggerOrEqualValue(start));
    }

    if (endDate != null) {
      final end = DateTime(
        endDate.year,
        endDate.month,
        endDate.day,
        23,
        59,
        59,
        999,
      );
      query.where(_db.transactions.date.isSmallerOrEqualValue(end));
    }

    query.orderBy([
      OrderingTerm.desc(_db.transactions.date),
      OrderingTerm.desc(_db.transactions.id),
    ]);

    final rows = await query.get();
    return rows.map(_mapJoinedRow).toList();
  }

  @override
  Future<int> createTransaction({
    required int accountId,
    required int categoryId,
    required TransactionType type,
    required int amount,
    required DateTime date,
    required String notes,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Transaction amount must be greater than 0');
    }

    final now = DateTime.now().toUtc();
    return _db.into(_db.transactions).insert(
          TransactionsCompanion.insert(
            uuid: _uuid.v4(),
            accountId: accountId,
            categoryId: categoryId,
            type: type.dbValue,
            amount: amount,
            date: DateFormatter.dateOnly(date),
            notes: Value(notes.trim()),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  @override
  Future<void> updateTransaction({
    required int id,
    required int categoryId,
    required TransactionType type,
    required int amount,
    required DateTime date,
    required String notes,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Transaction amount must be greater than 0');
    }

    await (_db.update(_db.transactions)..where((tbl) => tbl.id.equals(id)))
        .write(
      TransactionsCompanion(
        categoryId: Value(categoryId),
        type: Value(type.dbValue),
        amount: Value(amount),
        date: Value(DateFormatter.dateOnly(date)),
        notes: Value(notes.trim()),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  @override
  Future<void> deleteTransaction(int id) async {
    await (_db.delete(_db.transactions)..where((tbl) => tbl.id.equals(id)))
        .go();
  }

  TransactionWithCategory _mapJoinedRow(TypedResult row) {
    final tx = row.readTable(_db.transactions);
    final cat = row.readTable(_db.categories);

    return TransactionWithCategory(
      transaction: TransactionModel(
        id: tx.id,
        uuid: tx.uuid,
        accountId: tx.accountId,
        categoryId: tx.categoryId,
        type: TransactionType.fromDbValue(tx.type),
        amount: tx.amount,
        date: tx.date,
        notes: tx.notes,
        createdAt: tx.createdAt,
        updatedAt: tx.updatedAt,
      ),
      category: CategoryModel(
        id: cat.id,
        uuid: cat.uuid,
        name: cat.name,
        type: TransactionType.fromDbValue(cat.type),
        colorValue: cat.colorValue,
        isSystemFallback: cat.isSystemFallback,
        createdAt: cat.createdAt,
        updatedAt: cat.updatedAt,
      ),
    );
  }
}
