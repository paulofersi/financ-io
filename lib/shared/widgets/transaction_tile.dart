import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/constants/category_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/transaction_entity.dart';
import '../utils/icon_helper.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.category,
    this.onTap,
    this.onDelete,
    this.onLocationTap,
  });

  final TransactionEntity transaction;
  final CategoryEntity? category;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onLocationTap;

  String? get _locationLabel {
    final loc = transaction.location;
    if (loc == null) return null;
    if (loc.address != null && loc.address!.trim().isNotEmpty) return loc.address;
    if (loc.hasLocation) {
      return '${loc.latitude!.toStringAsFixed(4)}, ${loc.longitude!.toStringAsFixed(4)}';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final resolved = CategoryConstants.findById(transaction.categoryId) ?? category;
    final color = resolved != null ? IconHelper.colorFromHex(resolved.color) : AppColors.primary;
    final icon = resolved != null ? IconHelper.fromName(resolved.icon) : Icons.receipt;
    final locationLabel = _locationLabel;
    final hasLocation = locationLabel != null;

    Widget tile = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.title,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Formatters.relativeDate(transaction.date),
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                    if (hasLocation) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 12, color: AppColors.primary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              locationLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: AppColors.primary, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${transaction.isIncome ? '+' : '-'}${Formatters.currency(transaction.amount)}',
                    style: TextStyle(
                      color: transaction.isIncome ? AppColors.success : AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    transaction.isIncome ? 'Recebido' : 'Gasto',
                    style: TextStyle(
                      color: transaction.isIncome ? AppColors.success : AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              if (onLocationTap != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onLocationTap,
                  icon: Icon(
                    hasLocation ? Icons.edit_location_alt : Icons.add_location_alt_outlined,
                    color: AppColors.primary,
                    size: 22,
                  ),
                  tooltip: hasLocation ? 'Editar localização' : 'Adicionar localização',
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (onDelete == null) {
      return tile.animate().fadeIn(duration: 300.ms).slideX(begin: 0.05, end: 0);
    }

    return Dismissible(
      key: Key(transaction.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        return await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Excluir transação?'),
                content: Text('Remover "${transaction.title}" permanentemente?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                    child: const Text('Excluir'),
                  ),
                ],
              ),
            ) ??
            false;
      },
      onDismissed: (_) => onDelete?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.danger.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: AppColors.danger),
      ),
      child: tile,
    ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.05, end: 0);
  }
}
