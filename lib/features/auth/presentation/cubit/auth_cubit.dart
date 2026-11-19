import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final Login _login;
  final Logout _logout;
  final GetCurrentUser _getCurrentUser;

  AuthCubit({
    required Login login,
    required Logout logout,
    required GetCurrentUser getCurrentUser,
  })  : _login = login,
        _logout = logout,
        _getCurrentUser = getCurrentUser,
        super(const AuthInitial());

  /// Called once at startup. A network error keeps the stored session
  /// untouched and simply shows the login screen.
  Future<void> checkSession() async {
    final result = await _getCurrentUser(const NoParams());
    result.match(
          (_) => emit(const Unauthenticated()),
          (user) => emit(
        user == null ? const Unauthenticated() : Authenticated(user),
      ),
    );
  }

  Future<void> signIn(String identifier, String password) async {
    emit(const AuthLoading());
    final result = await _login(
      LoginParams(identifier: identifier, password: password),
    );
    result.match(
          (failure) => emit(Unauthenticated(error: failure.message)),
          (user) => emit(Authenticated(user)),
    );
  }

  Future<void> signOut() async {
    await _logout(const NoParams());
    emit(const Unauthenticated());
  }
}