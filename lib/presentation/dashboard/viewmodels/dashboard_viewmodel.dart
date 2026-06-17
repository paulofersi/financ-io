import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/category_constants.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/app_state.dart';
import '../../../domain/entities/category_entity.dart';
import '../../../domain/entities/dashboard_summary.dart';
import '../../../domain/entities/transaction_entity.dart';
import '../../../domain/repositories/salary_repository.dart';
import '../../../domain/repositories/transaction_repository.dart';
import '../models/dashboard_models.dart';

class DashboardViewModel extends StateNotifier<AsyncState<DashboardData>> {
  DashboardViewModel(this._txRepo, this._salaryRepo) : super(const AsyncState()) {
    load();
  }

  final TransactionRepository _txRepo;
  final SalaryRepository _salaryRepo;

  static const _defaultCategoryColors = ['#FF6B00', '#4D8DFF', '#00C853', '#FF8A3D', '#FF5252'];

  static final _monthLabelFormat = DateFormat('MMM', 'pt_BR');

  Future<void> load() async {
    state = AsyncState.loading();
    try {
      final now = DateTime.now();
      final transactions = await _txRepo.getTransactions();
      final categories = CategoryConstants.all;
      final salary = await _salaryRepo.getMonthlySalary(now.month, now.year);

      final monthTx = transactions
          .where((t) => t.date.month == now.month && t.date.year == now.year)
          .toList();
      final monthExpenses = monthTx.where((t) => !t.isIncome).toList();

      final income = monthTx.where((t) => t.isIncome).fold<double>(0, (s, t) => s + t.amount);
      final expense = monthExpenses.fold<double>(0, (s, t) => s + t.amount);
      final salaryAmount = salary?.amount ?? 0;
      final monthlyIncome = income + salaryAmount;

      final prevMonth = DateTime(now.year, now.month - 1, 1);
      final prevIncome = await _monthIncome(transactions, prevMonth.month, prevMonth.year);
      final prevExpense = _monthExpense(transactions, prevMonth.month, prevMonth.year);

      final summary = DashboardSummary(
        totalBalance: income - expense + salaryAmount,
        monthlyIncome: monthlyIncome,
        monthlyExpense: expense,
        monthlySavings: monthlyIncome - expense,
        salaryAmount: salaryAmount,
        incomePercentChange: _percentChange(monthlyIncome, prevIncome),
        expensePercentChange: _percentChange(expense, prevExpense),
      );

      final monthlyTrend = await _buildMonthlyTrend(transactions);
      final comparisonBars = _buildComparisonBars(summary);
      final monthTransactions = _buildRecentItems(
        monthTx..sort((a, b) => b.date.compareTo(a.date)),
        categories,
      );

      state = AsyncState.success(
        DashboardData(
          summary: summary,
          recentTransactions: _buildRecentItems(transactions.take(5).toList(), categories),
          monthTransactions: monthTransactions,
          categoryBreakdown: _buildCategoryBreakdown(monthExpenses, categories),
          monthlyTrend: monthlyTrend,
          comparisonBars: comparisonBars,
          salary: salary,
        ),
      );
    } catch (e) {
      state = AsyncState.withError(e.toString());
    }
  }

  CategoryEntity? findCategory(String categoryId, List<CategoryEntity> _) =>
      CategoryConstants.findById(categoryId);

  List<RecentTransactionItem> _buildRecentItems(
    List<TransactionEntity> transactions,
    List<CategoryEntity> categories,
  ) {
    return transactions
        .map(
          (tx) => RecentTransactionItem(
            transaction: tx,
            category: findCategory(tx.categoryId, categories),
          ),
        )
        .toList();
  }

  Future<List<MonthlyTrendPoint>> _buildMonthlyTrend(List<TransactionEntity> transactions) async {
    final now = DateTime.now();
    final points = <MonthlyTrendPoint>[];

    for (var i = 5; i >= 0; i--) {
      final date = DateTime(now.year, now.month - i, 1);
      final month = date.month;
      final year = date.year;

      final monthTx = transactions.where((t) => t.date.month == month && t.date.year == year);
      final txIncome = monthTx.where((t) => t.isIncome).fold<double>(0, (s, t) => s + t.amount);
      final expense = monthTx.where((t) => !t.isIncome).fold<double>(0, (s, t) => s + t.amount);

      final monthSalary = await _salaryRepo.getMonthlySalary(month, year);
      final income = txIncome + (monthSalary?.amount ?? 0);

      points.add(
        MonthlyTrendPoint(
          monthLabel: _capitalize(_monthLabelFormat.format(date)),
          income: income,
          expense: expense,
        ),
      );
    }

    return points;
  }

  List<ComparisonBarItem> _buildComparisonBars(DashboardSummary summary) {
    return [
      ComparisonBarItem(label: 'Receita', value: summary.monthlyIncome),
      ComparisonBarItem(label: 'Gasto', value: summary.monthlyExpense),
      ComparisonBarItem(label: 'Saldo', value: summary.monthlySavings),
    ];
  }

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  Future<double> _monthIncome(List<TransactionEntity> transactions, int month, int year) async {
    final txIncome = transactions
        .where((t) => t.isIncome && t.date.month == month && t.date.year == year)
        .fold<double>(0, (s, t) => s + t.amount);
    final monthSalary = await _salaryRepo.getMonthlySalary(month, year);
    return txIncome + (monthSalary?.amount ?? 0);
  }

  double _monthExpense(List<TransactionEntity> transactions, int month, int year) {
    return transactions
        .where((t) => !t.isIncome && t.date.month == month && t.date.year == year)
        .fold<double>(0, (s, t) => s + t.amount);
  }

  double _percentChange(double current, double previous) {
    if (previous == 0) return current == 0 ? 0 : 100;
    final change = ((current - previous) / previous) * 100;
    return double.parse(change.toStringAsFixed(2));
  }

  Map<String, double> _aggregateByCategory(List<TransactionEntity> expenses) {
    final totals = <String, double>{};
    for (final tx in expenses) {
      totals[tx.categoryId] = (totals[tx.categoryId] ?? 0) + tx.amount;
    }
    return totals;
  }

  List<CategoryBreakdownItem> _buildCategoryBreakdown(
    List<TransactionEntity> expenses,
    List<CategoryEntity> categories,
  ) {
    final totals = _aggregateByCategory(expenses);
    if (totals.isEmpty) return [];

    final grandTotal = totals.values.fold<double>(0, (sum, v) => sum + v);
    final sorted = totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return sorted.asMap().entries.map((entry) {
      final categoryId = entry.value.key;
      final amount = entry.value.value;
      final cat = findCategory(categoryId, categories);
      final percent = (amount / grandTotal * 100).round();

      return CategoryBreakdownItem(
        name: cat?.name ?? 'Outros',
        amount: amount,
        percent: percent,
        colorHex: cat?.color ?? _defaultCategoryColors[entry.key % _defaultCategoryColors.length],
      );
    }).toList();
  }
}

final dashboardViewModelProvider =
    StateNotifierProvider<DashboardViewModel, AsyncState<DashboardData>>((ref) {
      return DashboardViewModel(
        ref.watch(transactionRepositoryProvider),
        ref.watch(salaryRepositoryProvider),
      );
    });
