import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../../domain/entities/student.dart';
import '../../domain/entities/student_params.dart';
import '../cubit/student_form_cubit.dart';

class StudentFormPage extends StatelessWidget {
  final Student? student;
  const StudentFormPage({super.key, this.student});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<StudentFormCubit>(),
      child: _StudentFormView(student: student),
    );
  }
}

class _StudentFormView extends StatefulWidget {
  final Student? student;
  const _StudentFormView({this.student});

  @override
  State<_StudentFormView> createState() => _StudentFormViewState();
}

class _StudentFormViewState extends State<_StudentFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _username;
  late final TextEditingController _password;
  late final TextEditingController _phone;
  late final TextEditingController _guardianName;
  late final TextEditingController _guardianPhone;
  late final TextEditingController _fee;
  late final TextEditingController _notes;
  DateTime? _birthDate;

  bool get _isEdit => widget.student != null;

  @override
  void initState() {
    super.initState();
    final s = widget.student;
    _name = TextEditingController(text: s?.fullName);
    _username = TextEditingController();
    _password = TextEditingController();
    _phone = TextEditingController(text: s?.phone);
    _guardianName = TextEditingController(text: s?.guardianName);
    _guardianPhone = TextEditingController(text: s?.guardianPhone);
    _fee = TextEditingController(
      text: s == null ? '' : formatMoney(s.monthlyFee).replaceAll(' جنيه', ''),
    );
    _notes = TextEditingController(text: s?.notes);
    _birthDate = s?.birthDate;
  }

  @override
  void dispose() {
    for (final c in [
      _name, _username, _password, _phone,
      _guardianName, _guardianPhone, _fee, _notes,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _orNull(TextEditingController c) {
    final v = normalizeDigits(c.text.trim());
    return v.isEmpty ? null : v;
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 10),
      firstDate: DateTime(1940),
      lastDate: now,
    );
    if (d != null) setState(() => _birthDate = d);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final cubit = context.read<StudentFormCubit>();
    final fee = double.parse(normalizeDigits(_fee.text.trim()));

    if (_isEdit) {
      cubit.update(UpdateStudentParams(
        id: widget.student!.id,
        fullName: _name.text.trim(),
        phone: _orNull(_phone),
        birthDate: _birthDate,
        monthlyFee: fee,
        guardianName: _guardianName.text.trim().isEmpty
            ? null
            : _guardianName.text.trim(),
        guardianPhone: _orNull(_guardianPhone),
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      ));
    } else {
      cubit.create(CreateStudentParams(
        fullName: _name.text.trim(),
        username: _username.text.trim().toLowerCase(),
        password: _password.text,
        phone: _orNull(_phone),
        birthDate: _birthDate,
        monthlyFee: fee,
        guardianName: _guardianName.text.trim().isEmpty
            ? null
            : _guardianName.text.trim(),
        guardianPhone: _orNull(_guardianPhone),
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StudentFormCubit, StudentFormState>(
      listener: (context, state) {
        if (state is StudentFormSuccess) {
          showSnack(context, _isEdit ? 'تم حفظ التعديلات' : 'تمت إضافة الطالب');
          context.pop(true);
        } else if (state is StudentFormFailure) {
          showSnack(context, state.message, error: true);
        }
      },
      builder: (context, state) {
        final busy = state is StudentFormSubmitting;
        return Scaffold(
          appBar: AppBar(
            title: Text(_isEdit ? 'تعديل بيانات الطالب' : 'إضافة طالب'),
          ),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _name,
                    enabled: !busy,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'الاسم بالكامل *'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'الاسم مطلوب'
                        : null,
                  ),
                  if (!_isEdit) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _username,
                      enabled: !busy,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'[a-zA-Z0-9._-]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'اسم المستخدم (إنجليزي) *',
                        helperText: 'يستخدمه الطالب لتسجيل الدخول',
                      ),
                      validator: (v) =>
                      RegExp(r'^[a-zA-Z0-9._-]{3,30}$').hasMatch(v ?? '')
                          ? null
                          : '3 إلى 30 حرفًا إنجليزيًا أو أرقامًا',
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      enabled: !busy,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'كلمة المرور *',
                        helperText: 'ستظهر لك الآن لتعطيها للطالب',
                      ),
                      validator: (v) => (v == null || v.length < 6)
                          ? 'لا تقل عن 6 أحرف'
                          : null,
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phone,
                    enabled: !busy,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'رقم الهاتف'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _fee,
                    enabled: !busy,
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'قيمة الاشتراك الشهري (جنيه) *',
                    ),
                    validator: (v) {
                      final n = double.tryParse(normalizeDigits((v ?? '').trim()));
                      return (n == null || n < 0) ? 'أدخل قيمة صحيحة' : null;
                    },
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: busy ? null : _pickBirthDate,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'تاريخ الميلاد',
                        suffixIcon: _birthDate == null
                            ? const Icon(Icons.calendar_today_outlined)
                            : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () =>
                              setState(() => _birthDate = null),
                        ),
                      ),
                      child: Text(
                        _birthDate == null ? 'غير محدد' : formatDate(_birthDate!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _guardianName,
                    enabled: !busy,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'اسم ولي الأمر'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _guardianPhone,
                    enabled: !busy,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration:
                    const InputDecoration(labelText: 'هاتف ولي الأمر'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notes,
                    enabled: !busy,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'ملاحظات'),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: busy ? null : _submit,
                    child: busy
                        ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                        : Text(_isEdit ? 'حفظ التعديلات' : 'إضافة الطالب'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}