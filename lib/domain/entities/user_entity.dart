class UserEntity {
  const UserEntity({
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
}
