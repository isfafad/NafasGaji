import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/category_model.dart';

part 'app_database.g.dart';

/// Financial account (cashbook / wallet) table.
class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Category table for Cash In and Cash Out transactions.
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  TextColumn get type => text()(); // 'cash_in' | 'cash_out'
  IntColumn get colorValue => integer()();
  BoolColumn get isSystemFallback =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Financial transaction ledger table.
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();
  IntColumn get accountId =>
      integer().references(Accounts, #id, onDelete: KeyAction.cascade)();
  IntColumn get categoryId =>
      integer().references(Categories, #id, onDelete: KeyAction.restrict)();
  TextColumn get type => text()(); // 'cash_in' | 'cash_out'

  /// Whole Rupiah amount (> 0). SQLite INTEGER stores 64-bit signed integers
  /// (compatible with BIGINT in MySQL/PostgreSQL).
  IntColumn get amount => integer()();
  DateTimeColumn get date => dateTime()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

@DriftDatabase(tables: [Accounts, Categories, Transactions])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _seedDefaultCategories();
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _seedDefaultCategories() async {
    const uuidGen = Uuid();
    final now = DateTime.now().toUtc();

    final defaults = <CategoriesCompanion>[
      // Default Cash In categories
      CategoriesCompanion.insert(
        uuid: uuidGen.v4(),
        name: 'Gaji',
        type: TransactionType.cashIn.dbValue,
        colorValue: 0xFF1B8A5A,
        createdAt: now,
        updatedAt: now,
      ),
      CategoriesCompanion.insert(
        uuid: uuidGen.v4(),
        name: 'Bonus',
        type: TransactionType.cashIn.dbValue,
        colorValue: 0xFF00897B,
        createdAt: now,
        updatedAt: now,
      ),
      CategoriesCompanion.insert(
        uuid: uuidGen.v4(),
        name: 'Usaha / Freelance',
        type: TransactionType.cashIn.dbValue,
        colorValue: 0xFF1E88E5,
        createdAt: now,
        updatedAt: now,
      ),
      CategoriesCompanion.insert(
        uuid: uuidGen.v4(),
        name: 'Investasi',
        type: TransactionType.cashIn.dbValue,
        colorValue: 0xFF7CB342,
        createdAt: now,
        updatedAt: now,
      ),
      CategoriesCompanion.insert(
        uuid: uuidGen.v4(),
        name: 'Lainnya',
        type: TransactionType.cashIn.dbValue,
        colorValue: 0xFF546E7A,
        isSystemFallback: const Value(true),
        createdAt: now,
        updatedAt: now,
      ),

      // Default Cash Out categories
      CategoriesCompanion.insert(
        uuid: uuidGen.v4(),
        name: 'Makan & Minum',
        type: TransactionType.cashOut.dbValue,
        colorValue: 0xFFE53935,
        createdAt: now,
        updatedAt: now,
      ),
      CategoriesCompanion.insert(
        uuid: uuidGen.v4(),
        name: 'Transportasi',
        type: TransactionType.cashOut.dbValue,
        colorValue: 0xFFFB8C00,
        createdAt: now,
        updatedAt: now,
      ),
      CategoriesCompanion.insert(
        uuid: uuidGen.v4(),
        name: 'Tagihan & Utilitas',
        type: TransactionType.cashOut.dbValue,
        colorValue: 0xFF8E24AA,
        createdAt: now,
        updatedAt: now,
      ),
      CategoriesCompanion.insert(
        uuid: uuidGen.v4(),
        name: 'Belanja',
        type: TransactionType.cashOut.dbValue,
        colorValue: 0xFFD81B60,
        createdAt: now,
        updatedAt: now,
      ),
      CategoriesCompanion.insert(
        uuid: uuidGen.v4(),
        name: 'Kesehatan',
        type: TransactionType.cashOut.dbValue,
        colorValue: 0xFF00ACC1,
        createdAt: now,
        updatedAt: now,
      ),
      CategoriesCompanion.insert(
        uuid: uuidGen.v4(),
        name: 'Hiburan',
        type: TransactionType.cashOut.dbValue,
        colorValue: 0xFF5E35B1,
        createdAt: now,
        updatedAt: now,
      ),
      CategoriesCompanion.insert(
        uuid: uuidGen.v4(),
        name: 'Lainnya',
        type: TransactionType.cashOut.dbValue,
        colorValue: 0xFF6D4C41,
        isSystemFallback: const Value(true),
        createdAt: now,
        updatedAt: now,
      ),
    ];

    await batch((b) {
      b.insertAll(categories, defaults);
    });
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'nafas_gaji_db');
  }
}
