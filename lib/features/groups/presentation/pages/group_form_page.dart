import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../../domain/entities/group.dart';
import '../cubit/group_form_cubit.dart';

class GroupFormPage extends StatelessWidget {
  final Group? group;
  const GroupFormPage({super.key, this.group});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<GroupFormCubit>(),
      child: _GroupFormView(group: group),
    );
  }
}

class _GroupFormView extends StatefulWidget {
  final Group? group;
  const _GroupFormView({this.group});

  @override
  State<_GroupFormView> createState() => _GroupFormViewState();
}

class _GroupFormViewState extends State<_GroupFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _fee;
  late final Set<int> _days;
  int? _minutes;
  late bool _active;

  bool get _isEdit => widget.group != null;

  @override
  void initState() {
    super.initState();
    final g = widget.group;
    _name = TextEditingController(text: g?.name);
    _fee = TextEditingController(
      text: g?.defaultFee == null
          ? ''
          : formatMoney(g!.defaultFee!).replaceAll(' جنيه', ''),
    );
    _days = {...?g?.days};
    _minutes = g?.startMinutes;
    _active = g?.isActive ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _fee.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final initial = _minutes ?? 16 * 60;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    );
    if (t != null) setState(() => _minutes = t.hour * 60 + t.minute);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_days.isEmpty) {
      showSnack(context, 'اختر يومًا واحدًا على الأقل', error: true);
      return;
    }
    if (_minutes == null) {
      showSnack(context, 'حدد موعد المجموعة', error: true);
      return;
    }
    FocusScope.of(context).unfocus();
    final feeText = normalizeDigits(_fee.text.trim());

    context.read<GroupFormCubit>().save(
      SaveGroupParams(
        id: widget.group?.id,
        name: _name.text.trim(),
        days: _days.toList()..sort(),
        startMinutes: _minutes!,
        defaultFee: feeText.isEmpty ? null : double.parse(feeText),
        isActive: _active,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GroupFormCubit, GroupFormState>(
      listener: (context, state) {
        if (state is GroupFormSuccess) {
          showSnack(context, _isEdit ? 'تم حفظ التعديلات' : 'تمت إضافة المجموعة');
          context.pop(true);
        } else if (state is GroupFormFailure) {
          showSnack(context, state.message, error: true);
        }
      },
      builder: (context, state) {
        final busy = state is GroupFormSubmitting;
        return Scaffold(
          appBar: AppBar(
            title: Text(_isEdit ? 'تعديل المجموعة' : 'إضافة مجموعة'),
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
                    decoration: const InputDecoration(labelText: 'اسم المجموعة *'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'الاسم مطلوب'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  Text('الأيام *', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final d in weekOrder)
                        FilterChip(
                          label: Text(weekdayNames[d]),
                          selected: _days.contains(d),
                          onSelected: busy
                              ? null
                              : (v) => setState(
                                () => v ? _days.add(d) : _days.remove(d),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: busy ? null : _pickTime,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'موعد الحصة *',
                        suffixIcon: Icon(Icons.access_time),
                      ),
                      child: Text(
                        _minutes == null ? 'اختر الوقت' : formatMinutes(_minutes!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _fee,
                    enabled: !busy,
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'الاشتراك الافتراضي (جنيه)',
                      helperText: 'اختياري، يُستخدم كقيمة مقترحة للطلاب الجدد',
                    ),
                    validator: (v) {
                      final t = normalizeDigits((v ?? '').trim());
                      if (t.isEmpty) return null;
                      final n = double.tryParse(t);
                      return (n == null || n < 0) ? 'أدخل قيمة صحيحة' : null;
                    },
                  ),
                  if (_isEdit) ...[
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('المجموعة نشطة'),
                      value: _active,
                      onChanged: busy ? null : (v) => setState(() => _active = v),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: busy ? null : _submit,
                    child: busy
                        ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                        : Text(_isEdit ? 'حفظ التعديلات' : 'إضافة المجموعة'),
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