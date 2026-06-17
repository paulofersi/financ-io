import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financ_io/core/constants/app_constants.dart';
import 'package:financ_io/data/repositories/firebase/firebase_auth_repository.dart';

import '../../../helpers/firebase_test_helper.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late TestGoogleSignIn googleSignIn;

  setUp(() {
    firestore = createFakeFirestore();
    googleSignIn = TestGoogleSignIn();
  });

  group('FirebaseAuthRepository', () {
    group('currentUser', () {
      test('returns null when not signed in', () {
        final auth = createMockAuth(signedIn: false);
        final repo = FirebaseAuthRepository(
          auth: auth,
          firestore: firestore,
          googleSignIn: googleSignIn,
        );

        expect(repo.currentUser, isNull);
      });

      test('returns user entity when signed in', () {
        final mockUser = createMockUser(displayName: 'João Silva');
        final auth = createMockAuth(user: mockUser);
        final repo = FirebaseAuthRepository(
          auth: auth,
          firestore: firestore,
          googleSignIn: googleSignIn,
        );

        expect(repo.currentUser?.id, testUid);
        expect(repo.currentUser?.email, testEmail);
        expect(repo.currentUser?.name, 'João Silva');
      });
    });

    group('authStateChanges', () {
      test('emits null when signed out', () async {
        final auth = createMockAuth(signedIn: false);
        final repo = FirebaseAuthRepository(
          auth: auth,
          firestore: firestore,
          googleSignIn: googleSignIn,
        );

        expect(repo.authStateChanges, emits(null));
      });

      test('loads user from Firestore when document exists', () async {
        await seedUserDocument(firestore, name: 'Firestore Name');
        final auth = createMockAuth();
        final repo = FirebaseAuthRepository(
          auth: auth,
          firestore: firestore,
          googleSignIn: googleSignIn,
        );

        final user = await repo.authStateChanges.first;
        expect(user?.name, 'Firestore Name');
        expect(user?.email, testEmail);
      });

      test('falls back to auth profile when Firestore document is missing', () async {
        final auth = createMockAuth(user: createMockUser(displayName: 'Auth Name'));
        final repo = FirebaseAuthRepository(
          auth: auth,
          firestore: firestore,
          googleSignIn: googleSignIn,
        );

        final user = await repo.authStateChanges.first;
        expect(user?.name, 'Auth Name');
        expect(user?.email, testEmail);
      });
    });

    group('signInWithEmail', () {
      test('returns user after successful login', () async {
        final auth = MockFirebaseAuth();
        final repo = FirebaseAuthRepository(
          auth: auth,
          firestore: firestore,
          googleSignIn: googleSignIn,
        );

        final user = await repo.signInWithEmail(testEmail, testPassword);

        expect(user.email, testEmail);
        expect(user.id, isNotEmpty);
      });

      test('returns Firestore profile when user document exists', () async {
        final mockUser = createMockUser(uid: testUid, displayName: 'Auth Display');
        await seedUserDocument(firestore, uid: testUid, name: 'Perfil Firestore');
        final auth = MockFirebaseAuth(mockUser: mockUser);
        final repo = FirebaseAuthRepository(
          auth: auth,
          firestore: firestore,
          googleSignIn: googleSignIn,
        );

        final user = await repo.signInWithEmail(testEmail, testPassword);

        expect(user.name, 'Perfil Firestore');
        expect(user.id, testUid);
      });
    });

    group('signUp', () {
      test('creates auth user and saves profile to Firestore', () async {
        final auth = MockFirebaseAuth();
        final repo = FirebaseAuthRepository(
          auth: auth,
          firestore: firestore,
          googleSignIn: googleSignIn,
        );

        final user = await repo.signUp('Maria', 'maria@email.com', testPassword);

        expect(user.name, 'Maria');
        expect(user.email, 'maria@email.com');

        final doc = await firestore.collection(AppConstants.usersCollection).doc(user.id).get();
        expect(doc.exists, isTrue);
        expect(doc.data()?['name'], 'Maria');
        expect(doc.data()?['email'], 'maria@email.com');
      });
    });

    group('signInWithGoogle', () {
      test('saves Google user profile to Firestore', () async {
        final auth = MockFirebaseAuth();
        final repo = FirebaseAuthRepository(
          auth: auth,
          firestore: firestore,
          googleSignIn: googleSignIn,
        );

        final user = await repo.signInWithGoogle();

        expect(user.id, isNotEmpty);
        expect(user.email, isNotEmpty);

        final doc = await firestore.collection(AppConstants.usersCollection).doc(user.id).get();
        expect(doc.exists, isTrue);
      });

      test('throws when login is cancelled', () async {
        googleSignIn.setIsCancelled(true);
        final auth = MockFirebaseAuth();
        final repo = FirebaseAuthRepository(
          auth: auth,
          firestore: firestore,
          googleSignIn: googleSignIn,
        );

        expect(
          () => repo.signInWithGoogle(),
          throwsA(isA<Exception>().having((e) => e.toString(), 'message', contains('Login cancelado'))),
        );
      });
    });

    group('signOut', () {
      test('signs out from Firebase Auth and Google', () async {
        final auth = createMockAuth();
        final repo = FirebaseAuthRepository(
          auth: auth,
          firestore: firestore,
          googleSignIn: googleSignIn,
        );

        await repo.signOut();

        expect(auth.currentUser, isNull);
        expect(googleSignIn.didSignOut, isTrue);
      });
    });

    group('resetPassword', () {
      test('sends password reset email', () async {
        final auth = MockFirebaseAuth();
        final repo = FirebaseAuthRepository(
          auth: auth,
          firestore: firestore,
          googleSignIn: googleSignIn,
        );

        await expectLater(repo.resetPassword(testEmail), completes);
      });
    });
  });
}
