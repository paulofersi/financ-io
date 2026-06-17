import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/transaction_entity.dart';

class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.type,
    required this.title,
    required this.amount,
    required this.categoryId,
    required this.date,
    this.description,
    this.paymentMethod,
    this.location,
    this.createdAt,
  });

  final String id;
  final String type;
  final String title;
  final double amount;
  final String categoryId;
  final String? description;
  final DateTime date;
  final String? paymentMethod;
  final Map<String, dynamic>? location;
  final DateTime? createdAt;

  factory TransactionModel.fromEntity(TransactionEntity entity) => TransactionModel(
        id: entity.id,
        type: entity.type.name,
        title: entity.title,
        amount: entity.amount,
        categoryId: entity.categoryId,
        description: entity.description,
        date: entity.date,
        paymentMethod: entity.paymentMethod?.name,
        location: entity.location != null
            ? {
                'latitude': entity.location!.latitude,
                'longitude': entity.location!.longitude,
                'address': entity.location!.address,
              }
            : null,
        createdAt: entity.createdAt,
      );

  factory TransactionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final loc = data['location'] as Map<String, dynamic>?;
    return TransactionModel(
      id: doc.id,
      type: data['type'] as String? ?? 'expense',
      title: data['title'] as String? ?? '',
      amount: (data['amount'] as num?)?.toDouble() ?? 0,
      categoryId: data['categoryId'] as String? ?? '',
      description: data['description'] as String?,
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      paymentMethod: data['paymentMethod'] as String?,
      location: loc,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'type': type,
        'title': title,
        'amount': amount,
        'categoryId': categoryId,
        'description': description,
        'date': Timestamp.fromDate(date),
        'paymentMethod': paymentMethod,
        'location': location,
        'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      };

  TransactionEntity toEntity() {
    TransactionLocation? loc;
    if (location != null) {
      loc = TransactionLocation(
        latitude: (location!['latitude'] as num?)?.toDouble(),
        longitude: (location!['longitude'] as num?)?.toDouble(),
        address: location!['address'] as String?,
      );
    }
    return TransactionEntity(
      id: id,
      type: type == 'income' ? TransactionType.income : TransactionType.expense,
      title: title,
      amount: amount,
      categoryId: categoryId,
      description: description,
      date: date,
      paymentMethod: paymentMethod != null
          ? PaymentMethod.values.firstWhere(
              (e) => e.name == paymentMethod,
              orElse: () => PaymentMethod.pix,
            )
          : null,
      location: loc,
      createdAt: createdAt,
    );
  }
}
