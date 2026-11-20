import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _ds;
  AuthRepositoryImpl(this._ds);

  @override
  Future<Either<Failure, AppUser>> signIn({
    required String email,
    required String password,
  }) async {
    final result = await guardCall<AppUser>(() async {
      final id = await _ds.signIn(email, password);
      return _ds.fetchProfile(id);
    });

    return result.match(
          (failure) => Future.value(
        Left<Failure, AppUser>(
          // Supabase messages are English; show our Arabic default instead.
          failure is AuthFailure ? const AuthFailure() : failure,
        ),
      ),
          (user) async {
        if (!user.isActive) {
          await _ds.signOut();
          return const Left<Failure, AppUser>(
            AuthFailure('هذا الحساب موقوف، تواصل مع الشيخ'),
          );
        }
        return Right<Failure, AppUser>(user);
      },
    );
  }

  @override
  Future<Either<Failure, Unit>> signOut() =>
      guardCall(() async {
        await _ds.signOut();
        return unit;
      });

  @override
  Future<Either<Failure, AppUser?>> getCurrentUser() =>
      guardCall<AppUser?>(() async {
        final id = _ds.currentUserId;
        if (id == null) return null;
        final user = await _ds.fetchProfile(id);
        if (!user.isActive) {
          await _ds.signOut();
          return null;
        }
        return user;
      });

  @override
  Future<Either<Failure, Unit>> sendPasswordReset(String email) =>
      guardCall(() async {
        await _ds.sendPasswordReset(email);
        return unit;
      });

  @override
  Stream<void> get passwordRecoveryEvents => _ds.passwordRecoveryEvents;

  @override
  Future<Either<Failure, Unit>> updatePassword(String newPassword) =>
      guardCall(() async {
        await _ds.updatePassword(newPassword);
        return unit;
      });
}