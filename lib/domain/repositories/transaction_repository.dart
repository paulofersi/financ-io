import '../entities/transaction_entity.dart';

abstract class TransactionRepository {
  Stream<List<TransactionEntity>> watchTransactions({TransactionType? type});
  Future<List<TransactionEntity>> getTransactions({TransactionType? type});
  Future<TransactionEntity?> getById(String id);
  Future<TransactionEntity> create(TransactionEntity transaction);
  Future<void> update(TransactionEntity transaction);
  Future<void> delete(String id);
}
