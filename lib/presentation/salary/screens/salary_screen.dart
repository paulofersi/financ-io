import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/async_widgets.dart';
import '../../../shared/widgets/gradient_card.dart';
import '../../dashboard/viewmodels/dashboard_viewmodel.dart';
import '../viewmodels/salary_viewmodel.dart';

class SalaryScreen extends ConsumerStatefulWidget {
  const SalaryScreen({super.key});

  @override
  ConsumerState<SalaryScreen> createState() => _SalaryScreenState();
}

class _SalaryScreenState extends ConsumerState<SalaryScreen> {
  final _amountCtrl = TextEditingController();

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(salaryViewModelProvider);
    final isLoading = state.isLoading;

    if (state.data != null && _amountCtrl.text.isEmpty) {
      _amountCtrl.text = state.data!.amount.toStringAsFixed(2);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Salário'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
      ),
      body: AsyncBuilder(
        state: state,
        onRetry: () => ref.read(salaryViewModelProvider.notifier).loadCurrent(),
        empty: _buildForm(isLoading, null),
        builder: (salary) => _buildForm(isLoading, salary),
      ),
    );
  }

  Widget _buildForm(bool isLoading, dynamic salary) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (salary != null)
            GradientCard(
              gradient: AppColors.blueGradient,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Salário atual', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 8),
                  Text(
                    Formatters.currency(salary.amount),
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Recebido em ${salary.receivedAt != null ? Formatters.date(salary.receivedAt!) : '—'}',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          Text(
            salary != null ? 'Atualizar salário' : 'Cadastrar salário',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Apenas 1 salário principal por mês',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 20),
          AppTextField(
            controller: _amountCtrl,
            label: 'Valor (R\$)',
            hint: '5000.00',
            icon: Icons.attach_money,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      final amount = double.tryParse(_amountCtrl.text.replaceAll(',', '.')) ?? 0;
                      if (amount <= 0) {
                        context.showSnack('Informe um valor válido', isError: true);
                        return;
                      }
                      await ref.read(salaryViewModelProvider.notifier).saveSalary(amount);
                      if (mounted) {
                        context.showSnack('Salário salvo!');
                        ref.read(dashboardViewModelProvider.notifier).load();
                      }
                    },
              child: isLoading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(salary != null ? 'Atualizar' : 'Cadastrar'),
            ),
          ),
        ],
      ),
    );
  }
}
