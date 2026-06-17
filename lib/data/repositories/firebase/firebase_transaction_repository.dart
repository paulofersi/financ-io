import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/transaction_entity.dart';
import '../../../domain/repositories/transaction_repository.dart';
import '../../models/transaction_model.dart';

class FirebaseTransactionRepository implements TransactionRepository {
  FirebaseTransactionRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>>? get _col {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.transactionsCollection);
  }

  @override
  Stream<List<TransactionEntity>> watchTransactions({TransactionType? type}) {
    final col = _col;
    if (col == null) return Stream.value([]);
    Query<Map<String, dynamic>> query = col.orderBy('date', descending: true);
    if (type != null) query = query.where('type', isEqualTo: type.name);
    return query.snapshots().map((snap) =>
        snap.docs.map((d) => TransactionModel.fromFirestore(d).toEntity()).toList());
  }

  @override
  Future<TransactionEntity?> getById(String id) async {
    final col = _col;
    if (col == null) return null;
    final doc = await col.doc(id).get();
    if (!doc.exists) return null;
    return TransactionModel.fromFirestore(doc).toEntity();
  }

  @override
  Future<List<TransactionEntity>> getTransactions({TransactionType? type}) async {
    final col = _col;
    if (col == null) return [];
    Query<Map<String, dynamic>> query = col.orderBy('date', descending: true);
    if (type != null) query = query.where('type', isEqualTo: type.name);
    final snap = await query.get();
    return snap.docs.map((d) => TransactionModel.fromFirestore(d).toEntity()).toList();
  }

  @override
  Future<TransactionEntity> create(TransactionEntity transaction) async {
    final col = _col!;
    final model = TransactionModel.fromEntity(transaction);
    final ref = col.doc();
    await ref.set(model.toFirestore());
    return transaction.copyWithId(ref.id);
  }

  @override
  Future<void> update(TransactionEntity transaction) async {
    await _col!.doc(transaction.id).update(TransactionModel.fromEntity(transaction).toFirestore());
  }

  @override
  Future<void> delete(String id) async {
    await _col!.doc(id).delete();
  }
}

extension on TransactionEntity {
  TransactionEntity copyWithId(String newId) => TransactionEntity(
        id: newId,
        type: type,
        title: title,
        amount: amount,
        categoryId: categoryId,
        description: description,
        date: date,
        paymentMethod: paymentMethod,
        location: location,
        createdAt: createdAt,
      );
}
