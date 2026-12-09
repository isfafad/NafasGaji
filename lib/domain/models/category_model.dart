/// Supported transaction direction for both categories and transactions.
enum TransactionType {
  cashIn('cash_in'),
  cashOut('cash_out');

  const TransactionType(this.dbValue);

  final String dbValue;

  static TransactionType fromDbValue(String value) {
    return switch (value) {
      'cash_in' => TransactionType.cashIn,
      'cash_out' => TransactionType.cashOut,
      _ => throw ArgumentError('Unknown TransactionType: $value'),
    };
  }
}

/// Immutable domain model representing a transaction category.
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.uuid,
    required this.name,
    required this.type,
    required this.colorValue,
    required this.isSystemFallback,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String uuid;
  final String name;
  final TransactionType type;
  final int colorValue;
  final bool isSystemFallback;
  final DateTime createdAt;
  final DateTime updatedAt;

  CategoryModel copyWith({
    int? id,
    String? uuid,
    String? name,
    TransactionType? type,
    int? colorValue,
    bool? isSystemFallback,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      type: type ?? this.type,
      colorValue: colorValue ?? this.colorValue,
      isSystemFallback: isSystemFallback ?? this.isSystemFallback,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
