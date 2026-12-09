import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/date_formatter.dart';
import '../../domain/models/account_model.dart';
import '../../domain/models/category_model.dart';
import '../../domain/repositories/account_repository.dart';
import '../../domain/repositories/category_repository.dart';
import '../local/app_database.dart';

/// Local Drift implementation of [AccountRepository].
class DriftAccountRepository implements AccountRepository {
  DriftAccountRepository({
    required AppDatabase db,
    required CategoryRepository categoryRepository,
    Uuid? uuid,
  })  : _db = db,
        _categoryRepository = categoryRepository,
        _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final CategoryRepository _categoryRepository;
  final Uuid _uuid;

  @override
  Stream<List<AccountWithSummary>> watchAccountsWithSummary() {
    final query = _db.customSelect(
      '''
      SELECT
        a.id,
        a.uuid,
        a.name,
        a.created_at,
        a.updated_at,
        COALESCE(SUM(CASE WHEN t.type = 'cash_in' THEN t.amount ELSE 0 END), 0) AS total_cash_in,
        COALESCE(SUM(CASE WHEN t.type = 'cash_out' THEN t.amount ELSE 0 END), 0) AS total_cash_out,
        COUNT(t.id) AS tx_count
      FROM accounts a
      LEFT JOIN transactions t ON t.account_id = a.id
      GROUP BY a.id
      ORDER BY a.created_at ASC
      ''',
      readsFrom: {_db.accounts, _db.transactions},
    );

    return query.watch().map(
          (rows) => rows.map((row) {
            final account = AccountModel(
              id: row.read<int>('id'),
              uuid: row.read<String>('uuid'),
              name: row.read<String>('name'),
              createdAt: row.read<DateTime>('created_at'),
              updatedAt: row.read<DateTime>('updated_at'),
            );
            return AccountWithSummary(
              account: account,
              totalCashIn: row.read<int>('total_cash_in'),
              totalCashOut: row.read<int>('total_cash_out'),
              transactionCount: row.read<int>('tx_count'),
            );
          }).toList(),
        );
  }

  @override
  Future<AccountModel?> getAccountById(int id) async {
    final row = await (_db.select(_db.accounts)
          ..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<AccountModel> createAccount({
    required String name,
    int initialBalance = 0,
    String initialBalanceNote = 'Saldo Awal',
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Account name cannot be empty');
    }

    return _db.transaction(() async {
      final now = DateTime.now().toUtc();
      final accountUuid = _uuid.v4();
      final id = await _db.into(_db.accounts).insert(
            AccountsCompanion.insert(
              uuid: accountUuid,
              name: trimmed,
              createdAt: now,
              updatedAt: now,
            ),
          );

      if (initialBalance > 0) {
        final fallbackCashIn = await _categoryRepository
            .getFallbackCategory(TransactionType.cashIn);
        await _db.into(_db.transactions).insert(
              TransactionsCompanion.insert(
                uuid: _uuid.v4(),
                accountId: id,
                categoryId: fallbackCashIn.id,
                type: TransactionType.cashIn.dbValue,
                amount: initialBalance,
                date: DateFormatter.dateOnly(DateTime.now()),
                notes: Value(initialBalanceNote),
                createdAt: now,
                updatedAt: now,
              ),
            );
      }

      return AccountModel(
        id: id,
        uuid: accountUuid,
        name: trimmed,
        createdAt: now,
        updatedAt: now,
      );
    });
  }

  @override
  Future<void> updateAccount({
    required int id,
    required String name,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Account name cannot be empty');
    }

    await (_db.update(_db.accounts)..where((tbl) => tbl.id.equals(id))).write(
      AccountsCompanion(
        name: Value(trimmed),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  @override
  Future<void> deleteAccount(int id) async {
    await (_db.delete(_db.accounts)..where((tbl) => tbl.id.equals(id))).go();
  }

  @override
  Future<bool> accountNameExists(String name, {int? excludeId}) async {
    final normalized = name.trim().toLowerCase();
    final rows = await _db.select(_db.accounts).get();
    return rows.any(
      (row) =>
          row.id != excludeId && row.name.trim().toLowerCase() == normalized,
    );
  }

  AccountModel _toDomain(Account row) {
    return AccountModel(
      id: row.id,
      uuid: row.uuid,
      name: row.name,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
