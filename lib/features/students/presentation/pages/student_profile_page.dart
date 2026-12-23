import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../../domain/entities/student.dart';
import '../cubit/student_profile_cubit.dart';
import '../../../memorization/presentation/cubit/assignments_cubit.dart';
import '../../../memorization/presentation/widgets/assignments_card.dart';
class StudentProfilePage extends StatelessWidget {
  final String id;
  const StudentProfilePage({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<StudentProfileCubit>()..load(id)),
        BlocProvider(create: (_) => sl<AssignmentsCubit>()..load(id)),
      ],
      child: _ProfileView(id: id),
    );
  }
}

class _ProfileView extends StatelessWidget {
  final String id;
  const _ProfileView({required this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ملف الطالب')),
      body: BlocBuilder<StudentProfileCubit, StudentProfileState>(
        builder: (context, state) => switch (state) {
          StudentProfileLoading() =>
          const Center(child: CircularProgressIndicator()),
          StudentProfileError(:final message) => ErrorView(
            message: message,
            onRetry: () => context.read<StudentProfileCubit>().load(id),
          ),
          StudentProfileLoaded() => _Body(state: state),
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final StudentProfileLoaded state;
  const _Body({required this.state});

  Future<void> _edit(BuildContext context, Student s) async {
    await context.push('/sheikh/students/${s.id}/edit', extra: s);
    if (context.mounted) {
      context.read<StudentProfileCubit>().load(s.id, silent: true);
    }
  }
  Future<void> _recite(BuildContext context, Student s) async {
    await context.push('/sheikh/recite/${s.id}', extra: s);
    if (context.mounted) {
      context.read<AssignmentsCubit>().load(s.id, silent: true);
    }
  }
  Future<void> _toggle(BuildContext context, Student s) async {
    final ok = await confirmDialog(
      context,
      title: s.isActive ? 'إيقاف الطالب' : 'تفعيل الطالب',
      message: s.isActive
          ? 'سيُمنع من تسجيل الدخول وتتم إزالته من مجموعته. يمكنك إعادة تفعيله لاحقًا.'
          : 'سيتمكن الطالب من تسجيل الدخول مرة أخرى.',
      confirmLabel: s.isActive ? 'إيقاف' : 'تفعيل',
    );
    if (!ok || !context.mounted) return;
    final error = await context.read<StudentProfileCubit>().toggleActive();
    if (context.mounted) {
      showSnack(context, error ?? 'تم التحديث', error: error != null);
    }
  }

  Future<void> _resetPassword(BuildContext context) async {
    final pw = await showDialog<String>(
      context: context,
      builder: (_) => const _PasswordDialog(),
    );
    if (pw == null || !context.mounted) return;
    final error = await context.read<StudentProfileCubit>().resetPassword(pw);
    if (context.mounted) {
      showSnack(
        context,
        error ?? 'تم تغيير كلمة المرور. أبلغ بها الطالب.',
        error: error != null,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = state.student;
    final scheme = Theme.of(context).colorScheme;

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          child: Text(
                            s.fullName.isEmpty ? '?' : s.fullName.substring(0, 1),
                            style: const TextStyle(fontSize: 22),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            s.fullName,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.isActive ? 'نشط' : 'موقوف',
                      style: TextStyle(
                        color: s.isActive ? scheme.primary : scheme.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AssignmentsCard(studentId: s.id),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _InfoRow('اسم المستخدم', s.username ?? '-'),
                    _InfoRow('المجموعة', s.groupName ?? 'بدون مجموعة'),
                    _InfoRow('الاشتراك الشهري', formatMoney(s.monthlyFee)),
                    _InfoRow('الهاتف', s.phone ?? '-'),
                    _InfoRow('ولي الأمر', s.guardianName ?? '-'),
                    _InfoRow('هاتف ولي الأمر', s.guardianPhone ?? '-'),
                    _InfoRow('تاريخ الميلاد',
                        s.birthDate == null ? '-' : formatDate(s.birthDate!)),
                    _InfoRow('تاريخ الانضمام', formatDate(s.joinedAt)),
                    _InfoRow('ملاحظات', s.notes ?? '-'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (s.isActive) ...[
              FilledButton.icon(
                onPressed: state.busy ? null : () => _recite(context, s),
                icon: const Icon(Icons.menu_book_outlined),
                label: const Text('تسجيل تسميع'),
              ),
              const SizedBox(height: 8),
            ],
            OutlinedButton.icon(
              onPressed: state.busy
                  ? null
                  : () => context.push('/sheikh/history/${s.id}', extra: s),
              icon: const Icon(Icons.history),
              label: const Text('سجل التسميع'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: state.busy
                  ? null
                  : () => context.push(
                '/sheikh/attendance/student/${s.id}',
                extra: s.fullName,
              ),
              icon: const Icon(Icons.event_available_outlined),
              label: const Text('سجل الحضور'),
            ),

            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: state.busy ? null : () => _edit(context, s),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('تعديل البيانات'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: state.busy ? null : () => _resetPassword(context),
              icon: const Icon(Icons.lock_reset),
              label: const Text('إعادة تعيين كلمة المرور'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                foregroundColor: s.isActive ? scheme.error : scheme.primary,
              ),
              onPressed: state.busy ? null : () => _toggle(context, s),
              icon: Icon(s.isActive ? Icons.block : Icons.check_circle_outline),
              label: Text(s.isActive ? 'إيقاف الطالب' : 'إعادة تفعيل الطالب'),
            ),
          ],
        ),
        if (state.busy)
          const Positioned.fill(
            child: ColoredBox(
              color: Color(0x33000000),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label,
                style: TextStyle(color: Theme.of(context).hintColor)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog();

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _pw = TextEditingController();

  @override
  void dispose() {
    _pw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('كلمة مرور جديدة'),
      content: Form(
        key: _form,
        child: TextFormField(
          controller: _pw,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'كلمة المرور الجديدة'),
          validator: (v) =>
          (v == null || v.length < 6) ? 'لا تقل عن 6 أحرف' : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: () {
            if (_form.currentState!.validate()) {
              Navigator.pop(context, _pw.text);
            }
          },
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}
