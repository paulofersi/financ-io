class DashboardSummary {
  const DashboardSummary({
    required this.totalBalance,
    required this.monthlyIncome,
    required this.monthlyExpense,
    required this.monthlySavings,
    this.salaryAmount = 0,
    this.incomePercentChange = 0,
    this.expensePercentChange = 0,
  });

  final double totalBalance;
  final double monthlyIncome;
  final double monthlyExpense;
  final double monthlySavings;
  final double salaryAmount;
  final double incomePercentChange;
  final double expensePercentChange;
}
