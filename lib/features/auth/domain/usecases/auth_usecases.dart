import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class LoginParams extends Equatable {
  final String identifier;
  final String password;
  const LoginParams({required this.identifier, required this.password});

  @override
  List<Object?> get props => [identifier, password];
}

/// Accepts an email (sheikh) or a username (student).
class Login implements UseCase<AppUser, LoginParams> {
  final AuthRepository _repo;
  const Login(this._repo);

  @override
  Future<Either<Failure, AppUser>> call(LoginParams params) {
    final id = params.identifier.trim().toLowerCase();
    final email =
    id.contains('@') ? id : '$id@${AppConfig.studentEmailDomain}';
    return _repo.signIn(email: email, password: params.password);
  }
}

class Logout implements UseCase<Unit, NoParams> {
  final AuthRepository _repo;
  const Logout(this._repo);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => _repo.signOut();
}

class GetCurrentUser implements UseCase<AppUser?, NoParams> {
  final AuthRepository _repo;
  const GetCurrentUser(this._repo);

  @override
  Future<Either<Failure, AppUser?>> call(NoParams params) =>
      _repo.getCurrentUser();
}

class SendPasswordReset implements UseCase<Unit, String> {
  final AuthRepository _repo;
  const SendPasswordReset(this._repo);

  @override
  Future<Either<Failure, Unit>> call(String email) =>
      _repo.sendPasswordReset(email.trim().toLowerCase());



}
class UpdatePassword implements UseCase<Unit, String> {
  final AuthRepository _repo;
  const UpdatePassword(this._repo);

  @override
  Future<Either<Failure, Unit>> call(String newPassword) =>
      _repo.updatePassword(newPassword);
}

class WatchPasswordRecovery {
  final AuthRepository _repo;
  const WatchPasswordRecovery(this._repo);

  Stream<void> call() => _repo.passwordRecoveryEvents;
}
