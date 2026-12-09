import 'category_model.dart';

/// Immutable domain model representing a single Cash In or Cash Out entry.
class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.uuid,
    required this.accountId,
    required this.categoryId,
    required this.type,
    required this.amount,
    required this.date,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String uuid;
  final int accountId;
  final int categoryId;
  final TransactionType type;

  /// Whole Rupiah amount (> 0). Stored as 64-bit integer for MySQL/PostgreSQL parity.
  final int amount;
  final DateTime date;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  TransactionModel copyWith({
    int? id,
    String? uuid,
    int? accountId,
    int? categoryId,
    TransactionType? type,
    int? amount,
    DateTime? date,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Transaction joined with its Category metadata for display & PDF/chart usage.
class TransactionWithCategory {
  const TransactionWithCategory({
    required this.transaction,
    required this.category,
  });

  final TransactionModel transaction;
  final CategoryModel category;
}

/// Aggregated ledger summary shown on the sticky bottom bar.
class LedgerSummary {
  const LedgerSummary({
    required this.totalCashIn,
    required this.totalCashOut,
  });

  static const empty = LedgerSummary(totalCashIn: 0, totalCashOut: 0);

  final int totalCashIn;
  final int totalCashOut;

  int get balance => totalCashIn - totalCashOut;
}
