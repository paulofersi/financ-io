class SalaryEntity {
  const SalaryEntity({
    required this.id,
    required this.amount,
    required this.month,
    required this.year,
    this.receivedAt,
    this.createdAt,
  });

  final String id;
  final double amount;
  final int month;
  final int year;
  final DateTime? receivedAt;
  final DateTime? createdAt;
}
