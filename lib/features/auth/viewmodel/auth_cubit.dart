import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthInitial());

  final AuthRepository _repository;

  /// Restore session from local storage (call once at app start).
  void checkSession() {
    final user = _repository.currentUser;
    if (user != null) {
      emit(AuthAuthenticated(user));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> signIn({
    required String username,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.signIn(
        username: username,
        password: password,
      );
      emit(AuthAuthenticated(user));
    } on AppException catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> signUp({
    required String email,
    required String username,
    required String password,
    String? name,
  }) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.signUp(
        email: email,
        username: username,
        password: password,
        name: name,
      );
      emit(AuthAuthenticated(user));
    } on AppException catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  void signOut() {
    _repository.signOut();
    emit(const AuthUnauthenticated());
  }

  /// Clear a failure so the form can be tried again.
  void clearFailure() {
    if (state is AuthFailure) {
      emit(const AuthUnauthenticated());
    }
  }
}
