import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financ_io/core/constants/app_constants.dart';
import 'package:financ_io/data/repositories/firebase/firebase_transaction_repository.dart';
import 'package:financ_io/domain/entities/transaction_entity.dart';

import '../../../helpers/firebase_test_helper.dart';

void main() {
  late FakeFirebaseFirestore firestore;

  setUp(() {
    firestore = createFakeFirestore();
  });

  TransactionEntity sampleTransaction({
    String id = '',
    TransactionType type = TransactionType.expense,
    String title = 'Almoço',
    double amount = 35.0,
    DateTime? date,
  }) {
    return TransactionEntity(
      id: id,
      type: type,
      title: title,
      amount: amount,
      categoryId: 'food',
      date: date ?? DateTime(2026, 6, 15),
    );
  }

  Future<void> seedTransaction(
    String id, {
    TransactionType type = TransactionType.expense,
    String title = 'Almoço',
    double amount = 35.0,
    DateTime? date,
  }) async {
    await firestore
        .collection(AppConstants.usersCollection)
        .doc(testUid)
        .collection(AppConstants.transactionsCollection)
        .doc(id)
        .set({
      'type': type.name,
      'title': title,
      'amount': amount,
      'categoryId': 'food',
      'date': Timestamp.fromDate(date ?? DateTime(2026, 6, 15)),
      'createdAt': Timestamp.fromDate(DateTime(2026, 6, 15)),
    });
  }

  group('FirebaseTransactionRepository', () {
    test('returns empty list when user is not authenticated', () async {
      final auth = createMockAuth(signedIn: false);
      final repo = FirebaseTransactionRepository(firestore: firestore, auth: auth);

      expect(await repo.getTransactions(), isEmpty);
      expect(await repo.getById('any-id'), isNull);
      expect(repo.watchTransactions(), emits(isEmpty));
    });

    test('creates transaction and assigns Firestore document id', () async {
      final auth = createMockAuth();
      final repo = FirebaseTransactionRepository(firestore: firestore, auth: auth);

      final created = await repo.create(sampleTransaction());

      expect(created.id, isNotEmpty);
      expect(created.title, 'Almoço');
      expect(created.amount, 35.0);
    });

    test('gets transaction by id', () async {
      final auth = createMockAuth();
      final repo = FirebaseTransactionRepository(firestore: firestore, auth: auth);
      await seedTransaction('tx-1', title: 'Mercado');

      final transaction = await repo.getById('tx-1');

      expect(transaction?.title, 'Mercado');
      expect(transaction?.type, TransactionType.expense);
    });

    test('lists transactions ordered by date descending', () async {
      final auth = createMockAuth();
      final repo = FirebaseTransactionRepository(firestore: firestore, auth: auth);
      await seedTransaction('old', title: 'Antiga', date: DateTime(2026, 6, 1));
      await seedTransaction('new', title: 'Recente', date: DateTime(2026, 6, 20));

      final transactions = await repo.getTransactions();

      expect(transactions.length, 2);
      expect(transactions.first.title, 'Recente');
      expect(transactions.last.title, 'Antiga');
    });

    test('filters transactions by type', () async {
      final auth = createMockAuth();
      final repo = FirebaseTransactionRepository(firestore: firestore, auth: auth);
      await seedTransaction('expense-1', type: TransactionType.expense, title: 'Despesa');
      await seedTransaction('income-1', type: TransactionType.income, title: 'Salário');

      final expenses = await repo.getTransactions(type: TransactionType.expense);
      final incomes = await repo.getTransactions(type: TransactionType.income);

      expect(expenses.length, 1);
      expect(expenses.first.title, 'Despesa');
      expect(incomes.length, 1);
      expect(incomes.first.title, 'Salário');
    });

    test('updates transaction', () async {
      final auth = createMockAuth();
      final repo = FirebaseTransactionRepository(firestore: firestore, auth: auth);
      await seedTransaction('tx-update', title: 'Original');

      await repo.update(
        sampleTransaction(id: 'tx-update', title: 'Atualizado', amount: 50.0),
      );

      final updated = await repo.getById('tx-update');
      expect(updated?.title, 'Atualizado');
      expect(updated?.amount, 50.0);
    });

    test('deletes transaction', () async {
      final auth = createMockAuth();
      final repo = FirebaseTransactionRepository(firestore: firestore, auth: auth);
      await seedTransaction('tx-delete');

      await repo.delete('tx-delete');

      expect(await repo.getById('tx-delete'), isNull);
    });

    test('watchTransactions emits updates from Firestore', () async {
      final auth = createMockAuth();
      final repo = FirebaseTransactionRepository(firestore: firestore, auth: auth);
      final stream = repo.watchTransactions();

      await seedTransaction('stream-1', title: 'Stream Test');

      final transactions = await stream.first;
      expect(transactions.length, 1);
      expect(transactions.first.title, 'Stream Test');
    });
  });
}
