enum TxType { sent, received, paybill, buyGoods, withdraw, airtime }

class MpesaTransaction {
  const MpesaTransaction({
    required this.code,
    required this.type,
    required this.amount,
    required this.counterparty,
    required this.date,
    required this.category,
    this.balance,
    this.cost,
  });

  /// The unique M-Pesa transaction code, e.g. `SGH7K2L9QP`.
  final String code;
  final TxType type;
  final double amount;
  final String counterparty;
  final DateTime date;
  final String category;

  /// M-Pesa balance after the transaction, when the message includes it.
  final double? balance;

  /// Transaction fee charged by M-Pesa, when the message includes it.
  final double? cost;

  bool get isIncome => type == TxType.received;

  Map<String, dynamic> toJson() => {
        'code': code,
        'type': type.name,
        'amount': amount,
        'counterparty': counterparty,
        'date': date.toIso8601String(),
        'category': category,
        'balance': balance,
        'cost': cost,
      };

  factory MpesaTransaction.fromJson(Map<String, dynamic> json) {
    return MpesaTransaction(
      code: json['code'] as String,
      type: TxType.values.byName(json['type'] as String),
      amount: (json['amount'] as num).toDouble(),
      counterparty: json['counterparty'] as String,
      date: DateTime.parse(json['date'] as String),
      category: json['category'] as String,
      balance: (json['balance'] as num?)?.toDouble(),
      cost: (json['cost'] as num?)?.toDouble(),
    );
  }
}
