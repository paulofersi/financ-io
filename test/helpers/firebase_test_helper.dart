import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_mocks/google_sign_in_mocks.dart';

import 'package:financ_io/core/constants/app_constants.dart';

const testUid = 'test-user-id';
const testEmail = 'user@test.com';
const testPassword = 'password123';

MockUser createMockUser({
  String uid = testUid,
  String email = testEmail,
  String displayName = 'Test User',
  String? photoURL,
}) {
  return MockUser(
    uid: uid,
    email: email,
    displayName: displayName,
    photoURL: photoURL,
  );
}

MockFirebaseAuth createMockAuth({MockUser? user, bool signedIn = true}) {
  return MockFirebaseAuth(
    mockUser: user ?? createMockUser(),
    signedIn: signedIn,
  );
}

FakeFirebaseFirestore createFakeFirestore() => FakeFirebaseFirestore();

Future<void> seedUserDocument(
  FakeFirebaseFirestore firestore, {
  String uid = testUid,
  String name = 'Stored User',
  String email = testEmail,
}) async {
  await firestore.collection(AppConstants.usersCollection).doc(uid).set({
    'name': name,
    'email': email,
    'themeMode': 'dark',
    'createdAt': Timestamp.fromDate(DateTime(2026, 1, 1)),
  });
}

class TestGoogleSignInAccount extends MockGoogleSignInAccount {
  @override
  String get displayName => 'Google User';

  @override
  String get email => 'google@test.com';

  @override
  String? get photoUrl => 'https://photo.url';
}

class TestGoogleSignIn extends MockGoogleSignIn {
  bool didSignOut = false;

  @override
  Future<GoogleSignInAccount?> signIn() async {
    final result = await super.signIn();
    if (result == null) return null;
    return TestGoogleSignInAccount();
  }

  @override
  Future<GoogleSignInAccount?> signOut() async {
    didSignOut = true;
    return null;
  }
}
