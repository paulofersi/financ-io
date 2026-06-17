import '../entities/salary_entity.dart';

abstract class SalaryRepository {
  Stream<List<SalaryEntity>> watchSalaries();
  Future<SalaryEntity?> getMonthlySalary(int month, int year);
  Future<SalaryEntity> createSalary(SalaryEntity salary);
  Future<void> update(SalaryEntity salary);
  Future<void> delete(String id);
}
