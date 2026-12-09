import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/category_model.dart';
import '../../domain/repositories/category_repository.dart';
import '../local/app_database.dart';

/// Local Drift implementation of [CategoryRepository].
class DriftCategoryRepository implements CategoryRepository {
  DriftCategoryRepository({
    required AppDatabase db,
    Uuid? uuid,
  })  : _db = db,
        _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  @override
  Stream<List<CategoryModel>> watchCategoriesByType(TransactionType type) {
    final query = _db.select(_db.categories)
      ..where((tbl) => tbl.type.equals(type.dbValue))
      ..orderBy([
        (tbl) => OrderingTerm(expression: tbl.isSystemFallback),
        (tbl) => OrderingTerm(expression: tbl.name),
      ]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<List<CategoryModel>> getCategoriesByType(TransactionType type) async {
    final query = _db.select(_db.categories)
      ..where((tbl) => tbl.type.equals(type.dbValue))
      ..orderBy([
        (tbl) => OrderingTerm(expression: tbl.isSystemFallback),
        (tbl) => OrderingTerm(expression: tbl.name),
      ]);
    final rows = await query.get();
    return rows.map(_toDomain).toList();
  }

  @override
  Future<CategoryModel> getFallbackCategory(TransactionType type) async {
    final existing = await (_db.select(_db.categories)
          ..where(
            (tbl) =>
                tbl.type.equals(type.dbValue) &
                tbl.isSystemFallback.equals(true),
          ))
        .getSingleOrNull();

    if (existing != null) {
      return _toDomain(existing);
    }

    // Defensive recovery: ensure fallback always exists.
    final now = DateTime.now().toUtc();
    final categoryUuid = _uuid.v4();
    final colorValue =
        type == TransactionType.cashIn ? 0xFF546E7A : 0xFF6D4C41;
    final id = await _db.into(_db.categories).insert(
          CategoriesCompanion.insert(
            uuid: categoryUuid,
            name: 'Lainnya',
            type: type.dbValue,
            colorValue: colorValue,
            isSystemFallback: const Value(true),
            createdAt: now,
            updatedAt: now,
          ),
        );

    return CategoryModel(
      id: id,
      uuid: categoryUuid,
      name: 'Lainnya',
      type: type,
      colorValue: colorValue,
      isSystemFallback: true,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  Future<CategoryModel> createCategory({
    required String name,
    required TransactionType type,
    required int colorValue,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Category name cannot be empty');
    }

    final now = DateTime.now().toUtc();
    final categoryUuid = _uuid.v4();
    final id = await _db.into(_db.categories).insert(
          CategoriesCompanion.insert(
            uuid: categoryUuid,
            name: trimmed,
            type: type.dbValue,
            colorValue: colorValue,
            createdAt: now,
            updatedAt: now,
          ),
        );

    return CategoryModel(
      id: id,
      uuid: categoryUuid,
      name: trimmed,
      type: type,
      colorValue: colorValue,
      isSystemFallback: false,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  Future<void> updateCategory({
    required int id,
    required String name,
    required int colorValue,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Category name cannot be empty');
    }

    await (_db.update(_db.categories)..where((tbl) => tbl.id.equals(id))).write(
      CategoriesCompanion(
        name: Value(trimmed),
        colorValue: Value(colorValue),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  @override
  Future<void> deleteCategory(int id) async {
    await _db.transaction(() async {
      final target = await (_db.select(_db.categories)
            ..where((tbl) => tbl.id.equals(id)))
          .getSingleOrNull();
      if (target == null) return;

      if (target.isSystemFallback) {
        throw StateError('System fallback category cannot be deleted.');
      }

      final type = TransactionType.fromDbValue(target.type);
      final fallback = await getFallbackCategory(type);

      // Reassign existing transactions using this category to "Lainnya" (fallback)
      // instead of deleting the user's transactions.
      await (_db.update(_db.transactions)
            ..where((tbl) => tbl.categoryId.equals(id)))
          .write(
        TransactionsCompanion(
          categoryId: Value(fallback.id),
          updatedAt: Value(DateTime.now().toUtc()),
        ),
      );

      await (_db.delete(_db.categories)..where((tbl) => tbl.id.equals(id)))
          .go();
    });
  }

  @override
  Future<bool> categoryNameExists(
    String name,
    TransactionType type, {
    int? excludeId,
  }) async {
    final normalized = name.trim().toLowerCase();
    final rows = await (_db.select(_db.categories)
          ..where((tbl) => tbl.type.equals(type.dbValue)))
        .get();
    return rows.any(
      (row) =>
          row.id != excludeId && row.name.trim().toLowerCase() == normalized,
    );
  }

  CategoryModel _toDomain(Category row) {
    return CategoryModel(
      id: row.id,
      uuid: row.uuid,
      name: row.name,
      type: TransactionType.fromDbValue(row.type),
      colorValue: row.colorValue,
      isSystemFallback: row.isSystemFallback,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
