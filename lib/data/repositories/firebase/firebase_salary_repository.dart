import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/salary_entity.dart';
import '../../../domain/repositories/salary_repository.dart';
import '../../models/salary_model.dart';

class FirebaseSalaryRepository implements SalaryRepository {
  FirebaseSalaryRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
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
        .collection(AppConstants.salariesCollection);
  }

  @override
  Stream<List<SalaryEntity>> watchSalaries() {
    final col = _col;
    if (col == null) return Stream.value([]);
    return col.orderBy('year', descending: true).snapshots().map((snap) =>
        snap.docs.map((d) => SalaryModel.fromFirestore(d).toEntity()).toList());
  }

  @override
  Future<SalaryEntity?> getMonthlySalary(int month, int year) async {
    final col = _col;
    if (col == null) return null;
    final snap = await col.where('month', isEqualTo: month).where('year', isEqualTo: year).limit(1).get();
    if (snap.docs.isEmpty) return null;
    return SalaryModel.fromFirestore(snap.docs.first).toEntity();
  }

  @override
  Future<SalaryEntity> createSalary(SalaryEntity salary) async {
    final existing = await getMonthlySalary(salary.month, salary.year);
    if (existing != null) await delete(existing.id);
    final ref = _col!.doc();
    final model = SalaryModel.fromEntity(salary);
    await ref.set(model.toFirestore());
    return SalaryEntity(
      id: ref.id,
      amount: salary.amount,
      month: salary.month,
      year: salary.year,
      receivedAt: salary.receivedAt,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<void> update(SalaryEntity salary) async {
    await _col!.doc(salary.id).update(SalaryModel.fromEntity(salary).toFirestore());
  }

  @override
  Future<void> delete(String id) async {
    await _col!.doc(id).delete();
  }
}
