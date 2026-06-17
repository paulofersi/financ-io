import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/transaction_entity.dart';

void showTransactionMapBottomSheet(
  BuildContext context, {
  required TransactionEntity transaction,
  CategoryEntity? category,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF3A3A3A),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (transaction.isIncome ? AppColors.success : AppColors.primary).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  transaction.isIncome ? Icons.arrow_downward : Icons.shopping_bag,
                  color: transaction.isIncome ? AppColors.success : AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  transaction.title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${transaction.isIncome ? '+' : '-'}${Formatters.currency(transaction.amount)}',
            style: TextStyle(
              color: transaction.isIncome ? AppColors.success : AppColors.primary,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (category != null) ...[
            const SizedBox(height: 8),
            Text('Categoria: ${category.name}', style: TextStyle(color: AppColors.textSecondary)),
          ],
          if (transaction.location?.address != null) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on, color: AppColors.primary, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    transaction.location!.address!,
                    style: TextStyle(color: AppColors.textSecondary, height: 1.4),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Text(Formatters.relativeDate(transaction.date), style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    ),
  );
}
