import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'failures.dart';

Future<Either<Failure, T>> guardCall<T>(Future<T> Function() action) async {
  try {
    return Right(await action());
  } on AuthException catch (e) {
    return Left(AuthFailure(e.message));
  } on PostgrestException catch (e) {
    if (e.code == '42501') return const Left(PermissionFailure());
    if (e.code == '23505') {
      return const Left(ValidationFailure('هذا السجل موجود بالفعل'));
    }
    if (e.code == '23514' || e.code == 'P0001') {
      return Left(ValidationFailure(e.message));
    }
    return Left(ServerFailure(e.message));
  } on SocketException {
    return const Left(NetworkFailure());
  } catch (_) {
    return const Left(UnknownFailure());
  }
}