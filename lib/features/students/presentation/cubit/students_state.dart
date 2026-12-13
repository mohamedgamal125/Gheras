import 'package:equatable/equatable.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/entities/student.dart';

enum StudentFilter { all, active, inactive }

sealed class StudentsState extends Equatable {
  const StudentsState();

  @override
  List<Object?> get props => [];
}

class StudentsLoading extends StudentsState {
  const StudentsLoading();
}

class StudentsError extends StudentsState {
  final String message;
  const StudentsError(this.message);

  @override
  List<Object?> get props => [message];
}

class StudentsLoaded extends StudentsState {
  final List<Student> students;
  final String query;
  final StudentFilter filter;

  const StudentsLoaded({
    required this.students,
    this.query = '',
    this.filter = StudentFilter.active,
  });

  StudentsLoaded copyWith({String? query, StudentFilter? filter}) =>
      StudentsLoaded(
        students: students,
        query: query ?? this.query,
        filter: filter ?? this.filter,
      );

  List<Student> get visible {
    final q = normalizeDigits(query.trim().toLowerCase());
    return students.where((s) {
      final statusOk = switch (filter) {
        StudentFilter.all => true,
        StudentFilter.active => s.isActive,
        StudentFilter.inactive => !s.isActive,
      };
      if (!statusOk) return false;
      if (q.isEmpty) return true;
      return s.fullName.toLowerCase().contains(q) ||
          (s.phone ?? '').contains(q) ||
          (s.username ?? '').contains(q);
    }).toList();
  }

  @override
  List<Object?> get props => [students, query, filter];
}