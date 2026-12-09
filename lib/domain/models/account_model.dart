/// Immutable domain model representing a financial account / cashbook.
class AccountModel {
  const AccountModel({
    required this.id,
    required this.uuid,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String uuid;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;

  AccountModel copyWith({
    int? id,
    String? uuid,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AccountModel(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Account paired with its computed financial totals.
class AccountWithSummary {
  const AccountWithSummary({
    required this.account,
    required this.totalCashIn,
    required this.totalCashOut,
    required this.transactionCount,
  });

  final AccountModel account;
  final int totalCashIn;
  final int totalCashOut;
  final int transactionCount;

  int get balance => totalCashIn - totalCashOut;
}
