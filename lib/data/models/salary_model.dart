import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/salary_entity.dart';

class SalaryModel {
  const SalaryModel({
    required this.id,
    required this.amount,
    required this.month,
    required this.year,
    this.receivedAt,
    this.createdAt,
  });

  final String id;
  final double amount;
  final int month;
  final int year;
  final DateTime? receivedAt;
  final DateTime? createdAt;

  factory SalaryModel.fromEntity(SalaryEntity entity) => SalaryModel(
        id: entity.id,
        amount: entity.amount,
        month: entity.month,
        year: entity.year,
        receivedAt: entity.receivedAt,
        createdAt: entity.createdAt,
      );

  factory SalaryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return SalaryModel(
      id: doc.id,
      amount: (data['amount'] as num?)?.toDouble() ?? 0,
      month: data['month'] as int? ?? 1,
      year: data['year'] as int? ?? 2026,
      receivedAt: (data['receivedAt'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'amount': amount,
        'month': month,
        'year': year,
        'receivedAt': receivedAt != null ? Timestamp.fromDate(receivedAt!) : null,
        'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      };

  SalaryEntity toEntity() => SalaryEntity(
        id: id,
        amount: amount,
        month: month,
        year: year,
        receivedAt: receivedAt,
        createdAt: createdAt,
      );
}
