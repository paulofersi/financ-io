import '../../../domain/entities/category_entity.dart';
import '../../../domain/entities/dashboard_summary.dart';
import '../../../domain/entities/salary_entity.dart';
import '../../../domain/entities/transaction_entity.dart';

class CategoryBreakdownItem {
  const CategoryBreakdownItem({
    required this.name,
    required this.amount,
    required this.percent,
    required this.colorHex,
  });

  final String name;
  final double amount;
  final int percent;
  final String colorHex;
}

class RecentTransactionItem {
  const RecentTransactionItem({
    required this.transaction,
    this.category,
  });

  final TransactionEntity transaction;
  final CategoryEntity? category;
}

class MonthlyTrendPoint {
  const MonthlyTrendPoint({
    required this.monthLabel,
    required this.income,
    required this.expense,
  });

  final String monthLabel;
  final double income;
  final double expense;
}

class ComparisonBarItem {
  const ComparisonBarItem({
    required this.label,
    required this.value,
  });

  final String label;
  final double value;
}

class DashboardData {
  const DashboardData({
    required this.summary,
    required this.recentTransactions,
    required this.monthTransactions,
    required this.categoryBreakdown,
    required this.monthlyTrend,
    required this.comparisonBars,
    this.salary,
  });

  final DashboardSummary summary;
  final List<RecentTransactionItem> recentTransactions;
  final List<RecentTransactionItem> monthTransactions;
  final List<CategoryBreakdownItem> categoryBreakdown;
  final List<MonthlyTrendPoint> monthlyTrend;
  final List<ComparisonBarItem> comparisonBars;
  final SalaryEntity? salary;

  bool get hasCategoryChart => categoryBreakdown.isNotEmpty;
  bool get hasMonthlyTrend => monthlyTrend.any((p) => p.income > 0 || p.expense > 0);

  double get maxTrendValue {
    var max = 0.0;
    for (final p in monthlyTrend) {
      if (p.income > max) max = p.income;
      if (p.expense > max) max = p.expense;
    }
    return max > 0 ? max * 1.15 : 100;
  }

  double get maxComparisonValue {
    var max = 0.0;
    for (final b in comparisonBars) {
      if (b.value > max) max = b.value;
    }
    return max > 0 ? max * 1.15 : 100;
  }
}
