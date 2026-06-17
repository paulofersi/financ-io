import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/app_state.dart';
import '../../../domain/entities/salary_entity.dart';
import '../../../domain/repositories/salary_repository.dart';

class SalaryViewModel extends StateNotifier<AsyncState<SalaryEntity?>> {
  SalaryViewModel(this._repo) : super(const AsyncState()) {
    loadCurrent();
  }

  final SalaryRepository _repo;
  final _uuid = const Uuid();

  Future<void> loadCurrent() async {
    state = AsyncState.loading();
    try {
      final now = DateTime.now();
      final salary = await _repo.getMonthlySalary(now.month, now.year);
      state = salary == null ? AsyncState.empty() : AsyncState.success(salary);
    } catch (e) {
      state = AsyncState.withError(e.toString());
    }
  }

  Future<void> saveSalary(double amount, {DateTime? receivedAt}) async {
    state = AsyncState.loading();
    try {
      final now = DateTime.now();
      final salary = await _repo.createSalary(SalaryEntity(
        id: _uuid.v4(),
        amount: amount,
        month: now.month,
        year: now.year,
        receivedAt: receivedAt ?? now,
      ));
      state = AsyncState.success(salary);
    } catch (e) {
      state = AsyncState.withError(e.toString());
    }
  }
}

final salaryViewModelProvider =
    StateNotifierProvider<SalaryViewModel, AsyncState<SalaryEntity?>>((ref) {
  return SalaryViewModel(ref.watch(salaryRepositoryProvider));
});
