class SavingsGoal {
  final int id;
  final int userId;
  final String title;
  final double targetAmount;
  final double savedAmount;
  final DateTime deadline;

  SavingsGoal({
    required this.id,
    required this.userId,
    required this.title,
    required this.targetAmount,
    required this.savedAmount,
    required this.deadline,
  });

  double get progress => targetAmount > 0 ? savedAmount / targetAmount : 0.0;
  bool get isAchieved => savedAmount >= targetAmount;
  double get remaining => MathMax(0.0, targetAmount - savedAmount);

  static double MathMax(double a, double b) => a > b ? a : b;

  factory SavingsGoal.fromJson(Map<String, dynamic> json) {
    return SavingsGoal(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      title: json['title'] as String,
      targetAmount: (json['target_amount'] as num).toDouble(),
      savedAmount: (json['saved_amount'] as num).toDouble(),
      deadline: DateTime.parse(json['deadline'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'target_amount': targetAmount,
      'saved_amount': savedAmount,
      'deadline': deadline.toIso8601String(),
    };
  }
}
