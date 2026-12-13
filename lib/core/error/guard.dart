import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'failures.dart';

Future<Either<Failure, T>> guardCall<T>(Future<T> Function() action) async {
  try {
    return Right(await action());
  } on AuthException catch (e) {
    return Left(AuthFailure(e.message));
  } on FunctionException catch (e) {
    final details = e.details;
    final message = details is Map ? details['message'] as String? : null;
    if (e.status == 401) {
      return const Left(AuthFailure('انتهت الجلسة، سجّل الدخول مرة أخرى'));
    }
    if (e.status == 403) return const Left(PermissionFailure());
    if (e.status == 404) return Left(NotFoundFailure(message ?? 'العنصر غير موجود'));
    if (e.status == 400 || e.status == 409) {
      return Left(ValidationFailure(message ?? 'بيانات غير صحيحة'));
    }
    return Left(ServerFailure(message ?? 'تعذر تنفيذ العملية'));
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