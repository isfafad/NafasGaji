import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../domain/models/category_model.dart';

/// ViewModel responsible for persisting new or edited transactions.
class TransactionFormViewModel extends Notifier<bool> {
  @override
  bool build() => false; // isSaving

  Future<int> saveNewTransaction({
    required int accountId,
    required int categoryId,
    required TransactionType type,
    required int amount,
    required DateTime date,
    required String notes,
  }) async {
    state = true;
    try {
      return await ref.read(transactionRepositoryProvider).createTransaction(
            accountId: accountId,
            categoryId: categoryId,
            type: type,
            amount: amount,
            date: date,
            notes: notes,
          );
    } finally {
      state = false;
    }
  }

  Future<void> updateExistingTransaction({
    required int id,
    required int categoryId,
    required TransactionType type,
    required int amount,
    required DateTime date,
    required String notes,
  }) async {
    state = true;
    try {
      await ref.read(transactionRepositoryProvider).updateTransaction(
            id: id,
            categoryId: categoryId,
            type: type,
            amount: amount,
            date: date,
            notes: notes,
          );
    } finally {
      state = false;
    }
  }

  Future<void> deleteTransaction(int id) async {
    state = true;
    try {
      await ref.read(transactionRepositoryProvider).deleteTransaction(id);
    } finally {
      state = false;
    }
  }
}

final transactionFormViewModelProvider =
    NotifierProvider<TransactionFormViewModel, bool>(
  TransactionFormViewModel.new,
);
