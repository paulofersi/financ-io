import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/dashboard_summary.dart';
import '../../../shared/utils/icon_helper.dart';
import '../../../shared/widgets/async_widgets.dart';
import '../../../shared/widgets/gradient_card.dart';
import '../../../shared/widgets/transaction_tile.dart';
import '../models/dashboard_models.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import '../widgets/currency_quotes_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardViewModelProvider);
    final userName = ref.watch(authStateProvider).valueOrNull?.name ?? 'Usuário';
    ref.watch(themeModeProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: AsyncBuilder(
          state: state,
          onRetry: () => ref.read(dashboardViewModelProvider.notifier).load(),
          builder: (data) => RefreshIndicator(
            onRefresh: () => ref.read(dashboardViewModelProvider.notifier).load(),
            color: AppColors.primary,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _Header(name: userName)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _MainBalanceCard(summary: data.summary),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: 'Receita',
                            value: data.summary.monthlyIncome,
                            percent: data.summary.incomePercentChange,
                            isPositive: true,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            label: 'Gastos',
                            value: data.summary.monthlyExpense,
                            percent: data.summary.expensePercentChange,
                            isPositive: false,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 20)),
                const SliverToBoxAdapter(child: CurrencyQuotesCard()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: _CategoryChart(breakdown: data.categoryBreakdown),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _SalaryCard(
                      amount: data.summary.salaryAmount,
                      onTap: () => context.push('/salary'),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Transações recentes',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go('/transactions'),
                          child: const Row(
                            children: [Text('Ver todas'), Icon(Icons.chevron_right, size: 18)],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final item = data.recentTransactions[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                      child: TransactionTile(
                        transaction: item.transaction,
                        category: item.category,
                        onTap: () => context.push('/transaction/${item.transaction.id}/edit'),
                        onLocationTap: () => context.push('/transaction/${item.transaction.id}/edit'),
                      ),
                    );
                  }, childCount: data.recentTransactions.length),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.card,
            child: Icon(Icons.person, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Olá', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                Text(
                  name,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // TODO: fazer depois no segundo módulo
          // IconButton(
          //   onPressed: () {},
          //   icon: const Icon(Icons.notifications_outlined, color: AppColors.textPrimary),
          // ),
        ],
      ),
    ).animate().fadeIn();
  }
}

class _MainBalanceCard extends StatelessWidget {
  const _MainBalanceCard({required this.summary});
  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      height: 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Gasto do mês', style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            Formatters.currency(summary.monthlyExpense),
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          Row(
            children: [
              const Icon(Icons.savings_outlined, color: Colors.white70, size: 16),
              const SizedBox(width: 6),
              Text(
                'Saldo: ${Formatters.currency(summary.monthlySavings)}',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.percent,
    required this.isPositive,
  });

  final String label;
  final double value;
  final double percent;
  final bool isPositive;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 8),
          Text(
            Formatters.currency(value),
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                isPositive ? Icons.trending_up : Icons.trending_down,
                size: 14,
                color: isPositive ? AppColors.success : AppColors.primary,
              ),
              const SizedBox(width: 4),
              Text(
                '${percent > 0 ? '+' : ''}$percent%',
                style: TextStyle(
                  color: isPositive ? AppColors.success : AppColors.primary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }
}

class _CategoryChart extends StatelessWidget {
  const _CategoryChart({required this.breakdown});
  final List<CategoryBreakdownItem> breakdown;

  @override
  Widget build(BuildContext context) {
    if (breakdown.isEmpty) {
      return Container(
        height: 160,
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20)),
        child: Center(
          child: Text('Sem gastos no mês', style: TextStyle(color: AppColors.textSecondary)),
        ),
      );
    }

    const titleStyle = TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600);
    const chartRadius = 32.0;
    const centerRadius = 24.0;

    final sections = breakdown
        .map(
          (item) => PieChartSectionData(
            value: item.amount,
            color: IconHelper.colorFromHex(item.colorHex),
            title: '${item.percent}%',
            radius: chartRadius,
            titleStyle: titleStyle,
          ),
        )
        .toList();

    final legendItems = breakdown.take(4).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Gastos por categoria',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 3,
                  child: ClipRect(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 2,
                            centerSpaceRadius: centerRadius,
                            sections: sections,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: _CategoryLegend(items: legendItems)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryLegend extends StatelessWidget {
  const _CategoryLegend({required this.items});
  final List<CategoryBreakdownItem> items;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final color = IconHelper.colorFromHex(item.colorHex);

        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item.name,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SalaryCard extends StatelessWidget {
  const _SalaryCard({required this.amount, required this.onTap});
  final double amount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppColors.blueGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const Icon(Icons.work_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Salário do mês',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Text(
                    Formatters.currency(amount),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
