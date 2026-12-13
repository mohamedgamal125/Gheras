import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/common.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../memorization/presentation/widgets/memo_widgets.dart';
import '../cubit/student_home_cubit.dart';

class StudentAccountPage extends StatelessWidget {
  const StudentAccountPage({super.key});

  Future<void> _changePassword(BuildContext context) async {
    final pw = await showDialog<String>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );
    if (pw == null || !context.mounted) return;
    final error = await context.read<AuthCubit>().changePassword(pw);
    if (context.mounted) {
      showSnack(context, error ?? 'تم تغيير كلمة المرور', error: error != null);
    }
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'تسجيل الخروج',
      message: 'هل تريد تسجيل الخروج؟',
      confirmLabel: 'خروج',
    );
    if (ok && context.mounted) context.read<AuthCubit>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final home = context.watch<StudentHomeCubit>().state;
    final name = home is StudentHomeLoaded
        ? home.student.fullName
        : (auth is Authenticated ? auth.user.fullName : '');

    return Scaffold(
      appBar: AppBar(title: const Text('حسابي')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            child: Column(
              children: [
                InitialAvatar(name: name, radius: 36),
                const SizedBox(height: 10),
                Text(
                  name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                if (home is StudentHomeLoaded) ...[
                  const SizedBox(height: 12),
                  MemoInfoRow('اسم المستخدم', home.student.username ?? '-'),
                  MemoInfoRow(
                    'المجموعة',
                    home.student.groupName == null
                        ? 'بدون مجموعة'
                        : '${home.student.groupName} • ${formatDays(home.student.groupDays)}',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _changePassword(context),
            icon: const Icon(Icons.lock_reset),
            label: const Text('تغيير كلمة المرور'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            label: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _pw = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _pw.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('تغيير كلمة المرور'),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _pw,
              obscureText: true,
              autofocus: true,
              decoration:
              const InputDecoration(labelText: 'كلمة المرور الجديدة'),
              validator: (v) =>
              (v == null || v.length < 6) ? 'لا تقل عن 6 أحرف' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirm,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'تأكيد كلمة المرور'),
              validator: (v) => v != _pw.text ? 'غير متطابقتين' : null,
            ),
          ],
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
            if (_form.currentState!.validate()) Navigator.pop(context, _pw.text);
          },
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}