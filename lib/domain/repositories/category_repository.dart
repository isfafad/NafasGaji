import '../models/category_model.dart';

/// Abstract contract for Cash In / Cash Out category persistence.
abstract class CategoryRepository {
  /// Watches all categories of a specific [TransactionType].
  Stream<List<CategoryModel>> watchCategoriesByType(TransactionType type);

  /// Fetches all categories of a specific [TransactionType].
  Future<List<CategoryModel>> getCategoriesByType(TransactionType type);

  /// Returns the protected system fallback category ("Lainnya" / "Others") for [type].
  Future<CategoryModel> getFallbackCategory(TransactionType type);

  /// Creates a new custom category and returns the persisted model.
  Future<CategoryModel> createCategory({
    required String name,
    required TransactionType type,
    required int colorValue,
  });

  /// Updates an existing category's name and/or color.
  Future<void> updateCategory({
    required int id,
    required String name,
    required int colorValue,
  });

  /// Deletes a custom category atomically.
  /// Any existing transactions referencing [id] are reassigned to the
  /// corresponding type's system fallback ("Lainnya" / "Others") first.
  /// Throws [StateError] if attempting to delete a system fallback category.
  Future<void> deleteCategory(int id);

  /// Checks whether a category name already exists for [type] (case-insensitive).
  Future<bool> categoryNameExists(
    String name,
    TransactionType type, {
    int? excludeId,
  });
}
