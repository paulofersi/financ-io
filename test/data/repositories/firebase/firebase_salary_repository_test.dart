import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financ_io/core/constants/app_constants.dart';
import 'package:financ_io/data/repositories/firebase/firebase_salary_repository.dart';
import 'package:financ_io/domain/entities/salary_entity.dart';

import '../../../helpers/firebase_test_helper.dart';

void main() {
  late FakeFirebaseFirestore firestore;

  setUp(() {
    firestore = createFakeFirestore();
  });

  SalaryEntity sampleSalary({
    String id = '',
    double amount = 5000.0,
    int month = 6,
    int year = 2026,
  }) {
    return SalaryEntity(
      id: id,
      amount: amount,
      month: month,
      year: year,
      receivedAt: DateTime(year, month, 5),
    );
  }

  Future<void> seedSalary(
    String id, {
    double amount = 5000.0,
    int month = 6,
    int year = 2026,
  }) async {
    await firestore
        .collection(AppConstants.usersCollection)
        .doc(testUid)
        .collection(AppConstants.salariesCollection)
        .doc(id)
        .set({
      'amount': amount,
      'month': month,
      'year': year,
      'receivedAt': Timestamp.fromDate(DateTime(year, month, 5)),
      'createdAt': Timestamp.fromDate(DateTime(year, month, 5)),
    });
  }

  group('FirebaseSalaryRepository', () {
    test('returns empty stream when user is not authenticated', () async {
      final auth = createMockAuth(signedIn: false);
      final repo = FirebaseSalaryRepository(firestore: firestore, auth: auth);

      expect(repo.watchSalaries(), emits(isEmpty));
      expect(await repo.getMonthlySalary(6, 2026), isNull);
    });

    test('creates salary and returns entity with generated id', () async {
      final auth = createMockAuth();
      final repo = FirebaseSalaryRepository(firestore: firestore, auth: auth);

      final created = await repo.createSalary(sampleSalary());

      expect(created.id, isNotEmpty);
      expect(created.amount, 5000.0);
      expect(created.month, 6);
      expect(created.year, 2026);
    });

    test('getMonthlySalary returns salary for month and year', () async {
      final auth = createMockAuth();
      final repo = FirebaseSalaryRepository(firestore: firestore, auth: auth);
      await seedSalary('salary-1', amount: 4500.0, month: 5, year: 2026);

      final salary = await repo.getMonthlySalary(5, 2026);

      expect(salary?.amount, 4500.0);
      expect(salary?.month, 5);
    });

    test('createSalary replaces existing salary for same month and year', () async {
      final auth = createMockAuth();
      final repo = FirebaseSalaryRepository(firestore: firestore, auth: auth);
      await seedSalary('old-salary', amount: 4000.0, month: 6, year: 2026);

      final created = await repo.createSalary(sampleSalary(amount: 5500.0));

      final current = await repo.getMonthlySalary(6, 2026);
      expect(current?.amount, 5500.0);
      expect(current?.id, created.id);

      final oldDoc = await firestore
          .collection(AppConstants.usersCollection)
          .doc(testUid)
          .collection(AppConstants.salariesCollection)
          .doc('old-salary')
          .get();
      expect(oldDoc.exists, isFalse);
    });

    test('updates salary', () async {
      final auth = createMockAuth();
      final repo = FirebaseSalaryRepository(firestore: firestore, auth: auth);
      await seedSalary('salary-update', amount: 5000.0);

      await repo.update(sampleSalary(id: 'salary-update', amount: 5200.0));

      final updated = await repo.getMonthlySalary(6, 2026);
      expect(updated?.amount, 5200.0);
    });

    test('deletes salary', () async {
      final auth = createMockAuth();
      final repo = FirebaseSalaryRepository(firestore: firestore, auth: auth);
      await seedSalary('salary-delete');

      await repo.delete('salary-delete');

      expect(await repo.getMonthlySalary(6, 2026), isNull);
    });

    test('watchSalaries emits salaries ordered by year descending', () async {
      final auth = createMockAuth();
      final repo = FirebaseSalaryRepository(firestore: firestore, auth: auth);
      await seedSalary('salary-2025', year: 2025, month: 12);
      await seedSalary('salary-2026', year: 2026, month: 1);

      final salaries = await repo.watchSalaries().first;

      expect(salaries.length, 2);
      expect(salaries.first.year, 2026);
      expect(salaries.last.year, 2025);
    });
  });
}
