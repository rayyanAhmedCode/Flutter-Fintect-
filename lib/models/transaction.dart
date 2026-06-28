class Transaction {
  final int id;
  final int userId;
  final String type; // 'income' or 'expense'
  final double amount;
  final String category;
  final String notes;
  final DateTime date;
  final String paymentMethod;

  Transaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.category,
    required this.notes,
    required this.date,
    required this.paymentMethod,
  });

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String,
      notes: json['notes'] ?? '',
      date: DateTime.parse(json['date'] as String),
      paymentMethod: json['payment_method'] ?? 'Cash',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'amount': amount,
      'category': category,
      'notes': notes,
      'date': date.toIso8601String(),
      'payment_method': paymentMethod,
    };
  }
}
