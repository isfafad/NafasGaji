import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../domain/models/category_model.dart';

/// Reactive stream of categories filtered by [TransactionType].
final categoriesByTypeProvider =
    StreamProvider.family<List<CategoryModel>, TransactionType>((ref, type) {
  return ref.watch(categoryRepositoryProvider).watchCategoriesByType(type);
});

/// ViewModel for creating, renaming/recoloring, and safely deleting categories.
class CategoriesViewModel extends Notifier<void> {
  @override
  void build() {}

  Future<CategoryModel> createCategory({
    required String name,
    required TransactionType type,
    required int colorValue,
  }) {
    return ref.read(categoryRepositoryProvider).createCategory(
          name: name,
          type: type,
          colorValue: colorValue,
        );
  }

  Future<void> updateCategory({
    required int id,
    required String name,
    required int colorValue,
  }) {
    return ref.read(categoryRepositoryProvider).updateCategory(
          id: id,
          name: name,
          colorValue: colorValue,
        );
  }

  Future<void> deleteCategory(int id) {
    return ref.read(categoryRepositoryProvider).deleteCategory(id);
  }

  Future<bool> isNameTaken(
    String name,
    TransactionType type, {
    int? excludeId,
  }) {
    return ref
        .read(categoryRepositoryProvider)
        .categoryNameExists(name, type, excludeId: excludeId);
  }
}

final categoriesViewModelProvider = NotifierProvider<CategoriesViewModel, void>(
  CategoriesViewModel.new,
);
