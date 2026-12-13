import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final Login _login;
  final Logout _logout;
  final GetCurrentUser _getCurrentUser;
  final UpdatePassword _updatePassword;
  StreamSubscription<void>? _recoverySub;

  AuthCubit({
    required Login login,
    required Logout logout,
    required GetCurrentUser getCurrentUser,
    required UpdatePassword updatePassword,
    required WatchPasswordRecovery watchPasswordRecovery,
  })  : _login = login,
        _logout = logout,
        _getCurrentUser = getCurrentUser,
        _updatePassword = updatePassword,
        super(const AuthInitial()) {
    _recoverySub = watchPasswordRecovery().listen((_) {
      emit(const PasswordRecovery());
    });
  }

  /// [holdUntil] keeps the splash visible for a minimum time.
  Future<void> checkSession({Future<void>? holdUntil}) async {
    final result = await _getCurrentUser(const NoParams());
    if (holdUntil != null) await holdUntil;

    // A password-recovery link may have arrived meanwhile; don't override it.
    if (state is PasswordRecovery) return;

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

  /// Returns an error message, or null on success.
  Future<String?> completePasswordRecovery(String newPassword) async {
    final result = await _updatePassword(newPassword);
    final error = result.match((f) => f.message, (_) => null);
    if (error == null) await checkSession();
    return error;
  }

  @override
  Future<void> close() {
    _recoverySub?.cancel();
    return super.close();
  }

  Future<String?> changePassword(String newPassword) async {
    final result = await _updatePassword(newPassword);
    return result.match((f) => f.message, (_) => null);
  }
}