import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/async_widgets.dart';
import '../../dashboard/models/dashboard_models.dart';
import '../../dashboard/viewmodels/dashboard_viewmodel.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(themeModeProvider);
    final state = ref.watch(dashboardViewModelProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Relatórios')),
      body: AsyncBuilder(
        state: state,
        onRetry: () => ref.read(dashboardViewModelProvider.notifier).load(),
        builder: (data) => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SummaryRow(
                income: data.summary.monthlyIncome,
                expense: data.summary.monthlyExpense,
                savings: data.summary.monthlySavings,
              ),
              const SizedBox(height: 24),
              Text(
                'Evolução mensal',
                style: TextStyle(
                  color: context.textPrimaryColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _LegendDot(color: AppColors.success, label: 'Receita'),
                  const SizedBox(width: 16),
                  _LegendDot(color: AppColors.primary, label: 'Gasto'),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: data.hasMonthlyTrend
                    ? _MonthlyLineChart(data: data)
                    : _EmptyChart(message: 'Sem histórico nos últimos 6 meses'),
              ),
              const SizedBox(height: 24),
              Text(
                'Comparativo do mês',
                style: TextStyle(
                  color: context.textPrimaryColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 180,
                child: _MonthlyBarChart(data: data),
              ),
              const SizedBox(height: 24),
              Text(
                'Movimentações do mês',
                style: TextStyle(
                  color: context.textPrimaryColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              if (data.monthTransactions.isEmpty)
                const _EmptyChart(message: 'Nenhuma movimentação neste mês', height: 80)
              else
                ...data.monthTransactions.map((item) => _ReportTile(item: item)),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthlyLineChart extends StatelessWidget {
  const _MonthlyLineChart({required this.data});
  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final incomeSpots = <FlSpot>[];
    final expenseSpots = <FlSpot>[];

    for (var i = 0; i < data.monthlyTrend.length; i++) {
      final point = data.monthlyTrend[i];
      incomeSpots.add(FlSpot(i.toDouble(), point.income));
      expenseSpots.add(FlSpot(i.toDouble(), point.expense));
    }

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: data.maxTrendValue,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(color: AppColors.divider, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              getTitlesWidget: (value, _) {
                final index = value.toInt();
                if (index < 0 || index >= data.monthlyTrend.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    data.monthlyTrend[index].monthLabel,
                    style: TextStyle(color: context.textSecondaryColor, fontSize: 10),
                  ),
                );
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: incomeSpots,
            isCurved: true,
            color: AppColors.success,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(show: true, color: AppColors.success.withValues(alpha: 0.08)),
          ),
          LineChartBarData(
            spots: expenseSpots,
            isCurved: true,
            color: AppColors.primary,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(show: true, color: AppColors.primary.withValues(alpha: 0.08)),
          ),
        ],
      ),
    );
  }
}

class _MonthlyBarChart extends StatelessWidget {
  const _MonthlyBarChart({required this.data});
  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    const barColors = [AppColors.success, AppColors.primary, AppColors.accentBlue];

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: data.maxComparisonValue,
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, _) {
                final index = value.toInt();
                if (index < 0 || index >= data.comparisonBars.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    data.comparisonBars[index].label,
                    style: TextStyle(color: context.textSecondaryColor, fontSize: 11),
                  ),
                );
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: data.comparisonBars.asMap().entries.map((entry) {
          return BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: entry.value.value,
                color: barColors[entry.key % barColors.length],
                width: 28,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.income, required this.expense, required this.savings});
  final double income;
  final double expense;
  final double savings;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _chip(context, 'Receita', income, AppColors.success),
        const SizedBox(width: 8),
        _chip(context, 'Gasto', expense, AppColors.primary),
        const SizedBox(width: 8),
        _chip(context, 'Saldo', savings, AppColors.accentBlue),
      ],
    );
  }

  Widget _chip(BuildContext context, String label, double value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: context.textSecondaryColor, fontSize: 11)),
            const SizedBox(height: 4),
            Text(
              Formatters.currency(value),
              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: context.textSecondaryColor, fontSize: 12)),
      ],
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart({required this.message, this.height = 200});
  final String message;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Text(message, style: TextStyle(color: context.textSecondaryColor)),
      ),
    );
  }
}

class _ReportTile extends StatelessWidget {
  const _ReportTile({required this.item});
  final RecentTransactionItem item;

  @override
  Widget build(BuildContext context) {
    final tx = item.transaction;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  style: TextStyle(color: context.textPrimaryColor, fontWeight: FontWeight.w500),
                ),
                if (item.category != null)
                  Text(
                    item.category!.name,
                    style: TextStyle(color: context.textSecondaryColor, fontSize: 12),
                  ),
              ],
            ),
          ),
          Text(
            '${tx.isIncome ? '+' : '-'}${Formatters.currency(tx.amount)}',
            style: TextStyle(
              color: tx.isIncome ? AppColors.success : AppColors.danger,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
