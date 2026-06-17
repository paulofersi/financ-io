import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/currency_quote_entity.dart';
import '../viewmodels/currency_quotes_viewmodel.dart';

class CurrencyQuotesCard extends ConsumerWidget {
  const CurrencyQuotesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(currencyQuotesViewModelProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Cotações em tempo real',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              if (state.isError)
                IconButton(
                  onPressed: () => ref.read(currencyQuotesViewModelProvider.notifier).load(),
                  icon: Icon(Icons.refresh, color: AppColors.primary, size: 20),
                  tooltip: 'Atualizar cotações',
                ),
            ],
          ),
          const SizedBox(height: 12),
          _QuotesBody(state: state, onRetry: () => ref.read(currencyQuotesViewModelProvider.notifier).load()),
        ],
      ),
    ).animate().fadeIn(delay: 150.ms);
  }
}

class _QuotesBody extends StatelessWidget {
  const _QuotesBody({required this.state, required this.onRetry});

  final AsyncState<List<CurrencyQuoteEntity>> state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (state.isLoading || state.status == AppStatus.initial) {
      return const SizedBox(
        height: 88,
        child: Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2)),
      );
    }

    if (state.isError) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Não foi possível carregar as cotações',
              style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(state.error ?? 'Erro desconhecido', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 8),
            TextButton(onPressed: onRetry, child: const Text('Tentar novamente')),
          ],
        ),
      );
    }

    final quotes = state.data ?? [];
    if (quotes.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20)),
        child: Text('Nenhuma cotação disponível', style: TextStyle(color: AppColors.textSecondary)),
      );
    }

    return Row(
      children: [
        for (var i = 0; i < quotes.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(child: _QuoteTile(quote: quotes[i])),
        ],
      ],
    );
  }
}

class _QuoteTile extends StatelessWidget {
  const _QuoteTile({required this.quote});

  final CurrencyQuoteEntity quote;

  String get _label => switch (quote.code) {
        'USD' => 'Dólar',
        'BTC' => 'Bitcoin',
        _ => quote.code,
      };

  @override
  Widget build(BuildContext context) {
    final changeColor = quote.isPositiveChange ? AppColors.success : AppColors.primary;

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
          Text(_label, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 8),
          Text(
            Formatters.currency(quote.bid),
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
                quote.isPositiveChange ? Icons.trending_up : Icons.trending_down,
                size: 14,
                color: changeColor,
              ),
              const SizedBox(width: 4),
              Text(
                '${quote.pctChange > 0 ? '+' : ''}${quote.pctChange.toStringAsFixed(2)}%',
                style: TextStyle(color: changeColor, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
