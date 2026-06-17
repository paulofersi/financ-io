import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/user_entity.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../../firebase_options.dart';
import '../../models/user_model.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? _createGoogleSignIn();

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  static GoogleSignIn _createGoogleSignIn() {
    final clientId = defaultTargetPlatform == TargetPlatform.iOS
        ? DefaultFirebaseOptions.ios.androidClientId
        : null;
    return GoogleSignIn(
      scopes: const ['email', 'profile'],
      clientId: clientId,
    );
  }

  @override
  Stream<UserEntity?> get authStateChanges => _auth.authStateChanges().asyncMap((user) async {
        if (user == null) return null;
        return _fetchUser(user.uid, user.email ?? '', user.displayName);
      });

  @override
  UserEntity? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    return UserEntity(
      id: user.uid,
      name: user.displayName ?? '',
      email: user.email ?? '',
      photoUrl: user.photoURL,
    );
  }

  Future<UserEntity> _fetchUser(String uid, String email, String? displayName) async {
    final doc = await _firestore.collection(AppConstants.usersCollection).doc(uid).get();
    if (doc.exists) return UserModel.fromFirestore(doc).toEntity();
    return UserEntity(
      id: uid,
      name: displayName ?? email.split('@').first,
      email: email,
      photoUrl: _auth.currentUser?.photoURL,
    );
  }

  Future<UserEntity> _saveUser(UserModel model) async {
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(model.id)
        .set(model.toFirestore(), SetOptions(merge: true));
    return model.toEntity();
  }

  @override
  Future<UserEntity> signInWithEmail(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    final user = cred.user!;
    return _fetchUser(user.uid, user.email ?? email, user.displayName);
  }

  @override
  Future<UserEntity> signUp(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final user = cred.user!;
    await user.updateDisplayName(name);
    final model = UserModel(id: user.uid, name: name, email: email, createdAt: DateTime.now());
    return _saveUser(model);
  }

  @override
  Future<UserEntity> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) throw Exception('Login cancelado');

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final cred = await _auth.signInWithCredential(credential);
    final user = cred.user!;

    final model = UserModel(
      id: user.uid,
      name: user.displayName ?? googleUser.displayName ?? 'Usuário',
      email: user.email ?? googleUser.email,
      photoUrl: user.photoURL ?? googleUser.photoUrl,
      createdAt: DateTime.now(),
    );
    return _saveUser(model);
  }

  @override
  Future<void> signOut() async {
    await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
  }

  @override
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}
