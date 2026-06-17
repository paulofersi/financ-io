import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/category_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/transaction_entity.dart';
import '../../../shared/widgets/async_widgets.dart';
import '../../../shared/widgets/responsive_body.dart';
import '../../../shared/widgets/transaction_tile.dart';
import '../viewmodels/transaction_viewmodel.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _searchCtrl = TextEditingController();
  int _filterIndex = 0;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  TransactionType? get _type {
    if (_filterIndex == 1) return TransactionType.income;
    if (_filterIndex == 2) return TransactionType.expense;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transactionViewModelProvider);
    final vm = ref.read(transactionViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Transações'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/transaction/new'),
          ),
        ],
      ),
      body: ResponsiveBody(
        child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: vm.setSearch,
              style: TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Buscar transação...',
                prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: ['Todas', 'Entradas', 'Saídas'].asMap().entries.map((e) {
                final selected = _filterIndex == e.key;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: e.key < 2 ? 8 : 0),
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _filterIndex = e.key);
                        vm.load(type: _type);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : AppColors.card,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          e.value,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: selected ? Colors.white : AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: AsyncBuilder(
              state: state,
              onRetry: () => vm.load(type: _type),
              empty: EmptyView(
                title: 'Nenhuma transação',
                subtitle: 'Adicione sua primeira movimentação',
                actionLabel: 'Nova transação',
                onAction: () => context.push('/transaction/new'),
                icon: Icons.receipt_long_outlined,
              ),
              builder: (list) => ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final tx = list[index];
                  return TransactionTile(
                    transaction: tx,
                    category: CategoryConstants.findById(tx.categoryId),
                    onTap: () => context.push('/transaction/${tx.id}/edit'),
                    onLocationTap: () => context.push('/transaction/${tx.id}/edit'),
                    onDelete: () => vm.delete(tx.id),
                  );
                },
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}
