import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/app_user.dart';

abstract class AuthRepository {
  Future<Either<Failure, AppUser>> signIn({
    required String email,
    required String password,
  });
  Future<Either<Failure, Unit>> signOut();

  /// Right(null) means there is no stored session.
  Future<Either<Failure, AppUser?>> getCurrentUser();
  Future<Either<Failure, Unit>> sendPasswordReset(String email);
  /// Emits when the user opens a password-recovery email link.
  Stream<void> get passwordRecoveryEvents;
  Future<Either<Failure, Unit>> updatePassword(String newPassword);
}