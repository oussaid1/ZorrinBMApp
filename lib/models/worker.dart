/// Tracks a single cash movement between you and the worker.
/// Positive amounts mean you paid the worker (including advances),
/// negative amounts mean the worker returned money.
class MoneyMovement {
  MoneyMovement({
    required this.amount,
    required this.note,
    DateTime? date,
  }) : date = date ?? DateTime.now();

  final double amount;
  final String note;
  final DateTime date;
}

class Worker {
  Worker({
    String? id,
    required this.name,
    required this.role,
    required this.dailyRate,
    this.phone,
    int? daysWorked,
    int? daysAbsent,
    List<MoneyMovement>? movements,
  })  : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        daysWorked = daysWorked ?? 0,
        daysAbsent = daysAbsent ?? 0,
        movements = movements ?? [];

  final String id;
  final String name;
  final String role;
  final String? phone;
  double dailyRate;
  int daysWorked;
  int daysAbsent;
  final List<MoneyMovement> movements;

  double get totalPaid =>
      movements.fold(0, (sum, movement) => sum + movement.amount);

  double get totalEarned => daysWorked * dailyRate;

  /// Positive value means you owe the worker, negative means they were overpaid.
  double get balance => totalEarned - totalPaid;

  /// If the worker was overpaid, how many days must they work to settle.
  int get daysToSettle =>
      balance < 0 ? (-balance / dailyRate).ceil() : 0;
}
