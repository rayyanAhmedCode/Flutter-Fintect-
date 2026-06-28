class Budget {
  final int id;
  final int userId;
  final String category;
  final double budgetLimit;
  final double spentAmount;
  final String month; // YYYY-MM

  Budget({
    required this.id,
    required this.userId,
    required this.category,
    required this.budgetLimit,
    required this.spentAmount,
    required this.month,
  });

  double get progress => budgetLimit > 0 ? spentAmount / budgetLimit : 0.0;
  bool get isOverBudget => spentAmount > budgetLimit;

  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      category: json['category'] as String,
      budgetLimit: (json['budget_limit'] as num).toDouble(),
      spentAmount: (json['spent_amount'] as num).toDouble(),
      month: json['month'] as String,
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'category': category,
      'budget_limit': budgetLimit,
      'spent_amount': spentAmount,
      'month': month,
    };
  }
}
