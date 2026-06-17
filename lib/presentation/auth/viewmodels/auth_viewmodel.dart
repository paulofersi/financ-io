import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../../../core/providers/app_providers.dart';

import '../../../core/utils/app_state.dart';

import '../../../domain/entities/user_entity.dart';

import '../../../domain/repositories/auth_repository.dart';



class AuthViewModel extends StateNotifier<AsyncState<UserEntity?>> {

  AuthViewModel(this._authRepo) : super(const AsyncState());



  final AuthRepository _authRepo;



  Future<void> signIn(String email, String password) async {

    state = AsyncState.loading();

    try {

      final user = await _authRepo.signInWithEmail(email, password);

      state = AsyncState.success(user);

    } catch (e) {

      state = AsyncState.withError(_message(e));

    }

  }



  Future<void> signUp(String name, String email, String password) async {

    state = AsyncState.loading();

    try {

      final user = await _authRepo.signUp(name, email, password);

      state = AsyncState.success(user);

    } catch (e) {

      state = AsyncState.withError(_message(e));

    }

  }



  Future<void> signInWithGoogle() async {

    state = AsyncState.loading();

    try {

      final user = await _authRepo.signInWithGoogle();

      state = AsyncState.success(user);

    } catch (e) {

      state = AsyncState.withError(_message(e));

    }

  }



  Future<void> resetPassword(String email) async {

    state = AsyncState.loading();

    try {

      await _authRepo.resetPassword(email);

      state = AsyncState.success(null);

    } catch (e) {

      state = AsyncState.withError(_message(e));

    }

  }



  Future<void> signOut() async {

    await _authRepo.signOut();

    state = const AsyncState();

  }



  String _message(Object e) {

    final text = e.toString();

    if (text.contains('Login cancelado')) return 'Login cancelado';

    if (text.contains('network')) return 'Verifique sua conexão com a internet';

    return text.replaceFirst('Exception: ', '').replaceFirst('[firebase_auth/', '');

  }

}



final authViewModelProvider =

    StateNotifierProvider<AuthViewModel, AsyncState<UserEntity?>>((ref) {

  return AuthViewModel(ref.watch(authRepositoryProvider));

});


