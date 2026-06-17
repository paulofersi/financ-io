import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/category_entity.dart';
import '../../../domain/entities/transaction_entity.dart';
import '../../../shared/utils/icon_helper.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/responsive_body.dart';
import '../../../shared/widgets/transaction_location_field.dart';
import '../../dashboard/viewmodels/dashboard_viewmodel.dart';
import '../viewmodels/transaction_viewmodel.dart';

class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({super.key, this.transactionId});

  final String? transactionId;

  bool get isEditing => transactionId != null && transactionId!.isNotEmpty;

  @override
  ConsumerState<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  TransactionType _type = TransactionType.expense;
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  String? _categoryId;
  PaymentMethod _payment = PaymentMethod.pix;
  TransactionLocation? _location;
  bool _isFetchingLocation = false;
  bool _isLoadingTransaction = false;
  DateTime _date = DateTime.now();
  DateTime? _createdAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(transactionViewModelProvider.notifier).load();
      if (widget.isEditing) {
        await _loadTransaction(widget.transactionId!);
      }
    });
  }

  Future<void> _loadTransaction(String id) async {
    setState(() => _isLoadingTransaction = true);
    final tx = await ref.read(transactionViewModelProvider.notifier).getById(id);
    if (!mounted) return;
    if (tx == null) {
      setState(() => _isLoadingTransaction = false);
      context.showSnack('Transação não encontrada', isError: true);
      context.pop();
      return;
    }
    setState(() {
      _type = tx.type;
      _titleCtrl.text = tx.title;
      _amountCtrl.text = tx.amount.toStringAsFixed(2).replaceAll('.', ',');
      _descCtrl.text = tx.description ?? '';
      _categoryId = tx.categoryId;
      _payment = tx.paymentMethod ?? PaymentMethod.pix;
      _location = tx.location;
      _addressCtrl.text = tx.location?.address ?? '';
      _date = tx.date;
      _createdAt = tx.createdAt;
      _isLoadingTransaction = false;
    });
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _descCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _useCurrentLocation() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isFetchingLocation = true);
    try {
      final loc = await ref.read(transactionViewModelProvider.notifier).fetchCurrentLocation();
      if (!mounted) return;
      setState(() {
        _location = loc;
        _addressCtrl.text = loc.address ?? '';
      });
      messenger.showSnackBar(_snack('Localização capturada'));
    } catch (e) {
      messenger.showSnackBar(_snack(e.toString().replaceFirst('Exception: ', ''), isError: true));
    } finally {
      if (mounted) setState(() => _isFetchingLocation = false);
    }
  }

  void _clearLocation() {
    setState(() {
      _location = null;
      _addressCtrl.clear();
    });
  }

  Future<void> _pickOnMap() async {
    final router = GoRouter.of(context);
    final result = await router.push<TransactionLocation>(
      '/location/pick',
      extra: _location,
    );
    if (!mounted || result == null) return;
    setState(() {
      _location = result;
      _addressCtrl.text = result.address ?? '';
    });
  }

  Future<void> _save() async {
    if (_titleCtrl.text.isEmpty || _amountCtrl.text.isEmpty || _categoryId == null) {
      context.showSnack('Preencha todos os campos obrigatórios', isError: true);
      return;
    }
    final amount = double.tryParse(_amountCtrl.text.replaceAll(',', '.')) ?? 0;
    final vm = ref.read(transactionViewModelProvider.notifier);
    final location = vm.resolveLocation(
      gpsLocation: _location,
      addressText: _addressCtrl.text,
    );

    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    if (widget.isEditing) {
      await vm.update(
        id: widget.transactionId!,
        type: _type,
        title: _titleCtrl.text.trim(),
        amount: amount,
        categoryId: _categoryId!,
        description: _descCtrl.text.isEmpty ? null : _descCtrl.text.trim(),
        date: _date,
        paymentMethod: _type == TransactionType.expense ? _payment : null,
        location: location,
        createdAt: _createdAt,
      );
    } else {
      await vm.create(
        type: _type,
        title: _titleCtrl.text.trim(),
        amount: amount,
        categoryId: _categoryId!,
        description: _descCtrl.text.isEmpty ? null : _descCtrl.text.trim(),
        paymentMethod: _type == TransactionType.expense ? _payment : null,
        location: location,
      );
    }

    if (!context.mounted) return;
    final saveState = ref.read(transactionViewModelProvider);
    if (saveState.isError) {
      messenger.showSnackBar(_snack(saveState.error!, isError: true));
      return;
    }
    messenger.showSnackBar(_snack(widget.isEditing ? 'Transação atualizada!' : 'Transação salva!'));
    router.pop();
    ref.read(dashboardViewModelProvider.notifier).load();
  }

  SnackBar _snack(String message, {bool isError = false}) {
    return SnackBar(
      content: Text(message),
      backgroundColor: isError ? AppColors.danger : AppColors.card,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    );
  }

  List<CategoryEntity> _filteredCategories(List<CategoryEntity> cats) {
    return cats
        .where(
          (c) => _type == TransactionType.income
              ? c.type == CategoryType.income
              : c.type == CategoryType.expense,
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(transactionViewModelProvider);
    final categories = _filteredCategories(
      ref.read(transactionViewModelProvider.notifier).categories,
    );
    final isSaving = ref.watch(transactionViewModelProvider).isLoading;
    final isBusy = isSaving || _isLoadingTransaction;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Editar transação' : 'Nova transação'),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
      ),
      body: _isLoadingTransaction
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              child: ResponsiveBody(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!widget.isEditing)
                      Row(
                        children: [
                          Expanded(
                            child: _TypeChip(
                              label: 'Despesa',
                              selected: _type == TransactionType.expense,
                              color: AppColors.primary,
                              onTap: () => setState(() {
                                _type = TransactionType.expense;
                                _categoryId = null;
                              }),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _TypeChip(
                              label: 'Entrada',
                              selected: _type == TransactionType.income,
                              color: AppColors.success,
                              onTap: () => setState(() {
                                _type = TransactionType.income;
                                _categoryId = null;
                              }),
                            ),
                          ),
                        ],
                      )
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        decoration: BoxDecoration(
                          color: (_type == TransactionType.expense
                                  ? AppColors.primary
                                  : AppColors.success)
                              .withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _type == TransactionType.expense
                                ? AppColors.primary
                                : AppColors.success,
                          ),
                        ),
                        child: Text(
                          _type == TransactionType.expense ? 'Despesa' : 'Entrada',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _type == TransactionType.expense
                                ? AppColors.primary
                                : AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    AppTextField(
                      controller: _titleCtrl,
                      label: 'Título',
                      hint: 'Ex: iFood, Freelance...',
                      icon: Icons.title,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _amountCtrl,
                      label: 'Valor (R\$)',
                      hint: '0,00',
                      icon: Icons.attach_money,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 16),
                    Text('Categoria', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((cat) {
                        final selected = _categoryId == cat.id;
                        final color = IconHelper.colorFromHex(cat.color);
                        return GestureDetector(
                          onTap: () => setState(() => _categoryId = cat.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected ? color.withValues(alpha: 0.2) : AppColors.card,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: selected ? color : Colors.transparent),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(IconHelper.fromName(cat.icon), size: 16, color: color),
                                const SizedBox(width: 6),
                                Text(
                                  cat.name,
                                  style: TextStyle(
                                    color: selected ? color : AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    if (_type == TransactionType.expense) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Pagamento',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: PaymentMethod.expenseFormOptions.map((m) {
                          final selected = _payment == m;
                          return ChoiceChip(
                            label: Text(m.label),
                            selected: selected,
                            onSelected: (_) => setState(() => _payment = m),
                            selectedColor: AppColors.primary.withValues(alpha: 0.3),
                            labelStyle: TextStyle(
                              color: selected ? AppColors.primary : AppColors.textSecondary,
                              fontSize: 12,
                            ),
                            backgroundColor: AppColors.card,
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _descCtrl,
                      label: 'Descrição (opcional)',
                      hint: 'Detalhes...',
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    TransactionLocationField(
                      addressController: _addressCtrl,
                      location: _location,
                      isLoading: _isFetchingLocation,
                      onUseCurrentLocation: _useCurrentLocation,
                      onPickOnMap: _pickOnMap,
                      onClear: _clearLocation,
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isBusy ? null : _save,
                        child: isBusy
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Text(widget.isEditing ? 'Atualizar' : 'Salvar'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.2) : AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? color : const Color(0xFF2A2A2A)),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? color : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
