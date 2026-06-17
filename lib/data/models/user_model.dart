import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user_entity.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.themeMode = 'dark',
    this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final String themeMode;
  final DateTime? createdAt;

  factory UserModel.fromEntity(UserEntity entity) => UserModel(
        id: entity.id,
        name: entity.name,
        email: entity.email,
        photoUrl: entity.photoUrl,
        themeMode: entity.themeMode,
        createdAt: entity.createdAt,
      );

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UserModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      themeMode: data['themeMode'] as String? ?? 'dark',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'email': email,
        'photoUrl': photoUrl,
        'themeMode': themeMode,
        'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      };

  UserEntity toEntity() => UserEntity(
        id: id,
        name: name,
        email: email,
        photoUrl: photoUrl,
        themeMode: themeMode,
        createdAt: createdAt,
      );
}
