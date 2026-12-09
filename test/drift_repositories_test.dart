import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nafas_gaji/data/local/app_database.dart';
import 'package:nafas_gaji/data/repositories/drift_account_repository.dart';
import 'package:nafas_gaji/data/repositories/drift_category_repository.dart';
import 'package:nafas_gaji/data/repositories/drift_transaction_repository.dart';
import 'package:nafas_gaji/domain/models/category_model.dart';

void main() {
  late AppDatabase db;
  late DriftCategoryRepository categoryRepo;
  late DriftAccountRepository accountRepo;
  late DriftTransactionRepository transactionRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    categoryRepo = DriftCategoryRepository(db: db);
    accountRepo = DriftAccountRepository(
      db: db,
      categoryRepository: categoryRepo,
    );
    transactionRepo = DriftTransactionRepository(db: db);
  });

  tearDown(() async {
    await db.close();
  });

  test('seeds default categories including protected Lainnya fallbacks',
      () async {
    final inCats = await categoryRepo.getCategoriesByType(TransactionType.cashIn);
    final outCats =
        await categoryRepo.getCategoriesByType(TransactionType.cashOut);

    expect(inCats, isNotEmpty);
    expect(outCats, isNotEmpty);

    final inFallback =
        await categoryRepo.getFallbackCategory(TransactionType.cashIn);
    final outFallback =
        await categoryRepo.getFallbackCategory(TransactionType.cashOut);

    expect(inFallback.name, 'Lainnya');
    expect(inFallback.isSystemFallback, isTrue);
    expect(outFallback.name, 'Lainnya');
    expect(outFallback.isSystemFallback, isTrue);

    expect(
      () => categoryRepo.deleteCategory(inFallback.id),
      throwsA(isA<StateError>()),
    );
  });

  test('creating account with initial balance records automatic Cash In',
      () async {
    final account = await accountRepo.createAccount(
      name: 'Gaji Bulanan',
      initialBalance: 2474722,
      initialBalanceNote: 'Saldo Awal',
    );

    final txs = await transactionRepo.getTransactionsForAccount(account.id);
    expect(txs.length, 1);
    expect(txs.first.transaction.type, TransactionType.cashIn);
    expect(txs.first.transaction.amount, 2474722);
    expect(txs.first.transaction.notes, 'Saldo Awal');

    final summary = await transactionRepo.watchLedgerSummary(account.id).first;
    expect(summary.totalCashIn, 2474722);
    expect(summary.totalCashOut, 0);
    expect(summary.balance, 2474722);
  });

  test('deleting custom category reassigns existing transactions to Lainnya',
      () async {
    final account = await accountRepo.createAccount(name: 'Dompet');
    final customCat = await categoryRepo.createCategory(
      name: 'Kopi Susu',
      type: TransactionType.cashOut,
      colorValue: 0xFF6D4C41,
    );

    final txId = await transactionRepo.createTransaction(
      accountId: account.id,
      categoryId: customCat.id,
      type: TransactionType.cashOut,
      amount: 28000,
      date: DateTime(2026, 12, 9),
      notes: 'Es kopi gula aren',
    );

    await categoryRepo.deleteCategory(customCat.id);

    final txs = await transactionRepo.getTransactionsForAccount(account.id);
    expect(txs.length, 1);
    expect(txs.first.transaction.id, txId);
    expect(txs.first.transaction.amount, 28000);
    expect(txs.first.category.name, 'Lainnya');
    expect(txs.first.category.isSystemFallback, isTrue);
  });

  test('supports editing transaction fields and updating summary balance',
      () async {
    final account = await accountRepo.createAccount(
      name: 'Kas Utama',
      initialBalance: 500000,
    );
    final outCats =
        await categoryRepo.getCategoriesByType(TransactionType.cashOut);
    final inCats =
        await categoryRepo.getCategoriesByType(TransactionType.cashIn);

    final txId = await transactionRepo.createTransaction(
      accountId: account.id,
      categoryId: outCats.first.id,
      type: TransactionType.cashOut,
      amount: 100000,
      date: DateTime(2026, 12, 9),
      notes: 'Makan siang',
    );

    // Edit transaction: switch to Cash In and update amount & notes.
    await transactionRepo.updateTransaction(
      id: txId,
      categoryId: inCats.first.id,
      type: TransactionType.cashIn,
      amount: 250000,
      date: DateTime(2026, 12, 10),
      notes: 'Reimburse kantor',
    );

    final summary = await transactionRepo.watchLedgerSummary(account.id).first;
    expect(summary.totalCashIn, 750000);
    expect(summary.totalCashOut, 0);
    expect(summary.balance, 750000);

    // Delete account cascades transactions cleanly.
    await accountRepo.deleteAccount(account.id);
    final remaining = await transactionRepo.getTransactionsForAccount(account.id);
    expect(remaining, isEmpty);
  });
}
