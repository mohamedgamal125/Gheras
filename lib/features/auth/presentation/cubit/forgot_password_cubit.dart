import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/auth_usecases.dart';

sealed class ForgotPasswordState extends Equatable {
  const ForgotPasswordState();

  @override
  List<Object?> get props => [];
}

class ForgotPasswordInitial extends ForgotPasswordState {
  const ForgotPasswordInitial();
}

class ForgotPasswordLoading extends ForgotPasswordState {
  const ForgotPasswordLoading();
}

class ForgotPasswordSent extends ForgotPasswordState {
  const ForgotPasswordSent();
}

class ForgotPasswordError extends ForgotPasswordState {
  final String message;
  const ForgotPasswordError(this.message);

  @override
  List<Object?> get props => [message];
}

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  final SendPasswordReset _sendReset;

  ForgotPasswordCubit(this._sendReset) : super(const ForgotPasswordInitial());

  Future<void> submit(String email) async {
    emit(const ForgotPasswordLoading());
    final result = await _sendReset(email);
    result.match(
          (f) => emit(ForgotPasswordError(f.message)),
          (_) => emit(const ForgotPasswordSent()),
    );
  }
}