import '../entities/user_entity.dart';

abstract class AuthRepository {
  Stream<UserEntity?> get authStateChanges;
  UserEntity? get currentUser;

  Future<UserEntity> signInWithEmail(String email, String password);
  Future<UserEntity> signUp(String name, String email, String password);
  Future<UserEntity> signInWithGoogle();
  Future<void> signOut();
  Future<void> resetPassword(String email);
}
