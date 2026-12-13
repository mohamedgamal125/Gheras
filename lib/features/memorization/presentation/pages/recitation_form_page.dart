import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/common.dart';
import '../../../students/domain/entities/student.dart';
import '../../domain/entities/memorization_entities.dart';
import '../../domain/entities/memorization_enums.dart';
import '../../domain/entities/save_recitation_params.dart';
import '../cubit/recitation_form_cubit.dart';
import '../widgets/ayah_range_input.dart';
import '../widgets/memo_widgets.dart';

class RecitationFormPage extends StatelessWidget {
  final Student student;
  const RecitationFormPage({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RecitationFormCubit>()..load(student.id),
      child: Scaffold(
        appBar: AppBar(title: const Text('تسجيل تسميع')),
        body: BlocBuilder<RecitationFormCubit, RecitationFormState>(
          builder: (context, state) => switch (state) {
            RecitationFormLoading() =>
            const Center(child: CircularProgressIndicator()),
            RecitationFormError(:final message) => ErrorView(
              message: message,
              onRetry: () =>
                  context.read<RecitationFormCubit>().load(student.id),
            ),
            RecitationFormReady s => _FormBody(student: student, ready: s),
          },
        ),
      ),
    );
  }
}

class _NextBlock {
  bool enabled = false;
  final range = AyahRangeController();
}

class _FormBody extends StatefulWidget {
  final Student student;
  final RecitationFormReady ready;
  const _FormBody({required this.student, required this.ready});

  @override
  State<_FormBody> createState() => _FormBodyState();
}

class _FormBodyState extends State<_FormBody> {
  static const _scoreLabels = [
    'جودة الحفظ',
    'أحكام التجويد',
    'مخارج الحروف والنطق',
    'الطلاقة وعدم التوقف',
    'الالتزام بالمراجعة',
  ];

  final _formKey = GlobalKey<FormState>();
  final _session = AyahRangeController();
  final _nextNew = _NextBlock();
  final _nextReview = _NextBlock();
  final _notes = TextEditingController();
  final _evalNotes = TextEditingController();
  final _nextNotes = TextEditingController();

  SessionType _type = SessionType.newMemo;
  SessionStatus _status = SessionStatus.done;
  DateTime _date = DateTime.now();
  DateTime? _dueDate;
  String? _assignmentId;
  int _errors = 0;
  bool _detailed = false;
  OverallRating? _rating;
  final List<double> _scores = [8, 8, 8, 8, 8];

  List<Surah> get _surahs => widget.ready.surahs;
  bool get _busy => widget.ready.busy;
  bool get _needsEval => _status != SessionStatus.notDone;

  @override
  void dispose() {
    _session.dispose();
    _nextNew.range.dispose();
    _nextReview.range.dispose();
    _notes.dispose();
    _evalNotes.dispose();
    _nextNotes.dispose();
    super.dispose();
  }

  void _toggleAssignment(Assignment a, bool selected) {
    setState(() {
      if (!selected) {
        _assignmentId = null;
        return;
      }
      _assignmentId = a.id;
      _type = a.type;
      final s = _surahs.where((x) => x.id == a.surahId).firstOrNull;
      if (s != null) _session.setRange(s, a.fromAyah, a.toAyah);
    });
  }

  void _toggleNext(_NextBlock b, SessionType t, bool on) {
    setState(() => b.enabled = on);
    if (on && t == SessionType.newMemo && b.range.surahId == null) {
      _suggestContinuation(b);
    }
  }

  /// Same surah, the ayahs right after this session, same length.
  void _suggestContinuation(_NextBlock b) {
    final id = _session.surahId;
    final from = _session.fromValue;
    final to = _session.toValue;
    if (_type != SessionType.newMemo || id == null || from == null || to == null) {
      return;
    }
    final s = _surahs.where((x) => x.id == id).firstOrNull;
    if (s == null || to < from || to >= s.ayahCount) return;
    final start = to + 1;
    final end = (to + (to - from + 1)).clamp(start, s.ayahCount).toInt();
    b.range.setRange(s, start, end);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickDue() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now.add(const Duration(days: 3)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (d != null) setState(() => _dueDate = d);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_needsEval && !_detailed && _rating == null) {
      showSnack(context, 'اختر التقييم العام', error: true);
      return;
    }
    FocusScope.of(context).unfocus();

    String? clean(String t) => t.trim().isEmpty ? null : t.trim();

    final next = <NextAssignmentInput>[];
    void addNext(_NextBlock b, SessionType t) {
      if (!b.enabled) return;
      next.add(NextAssignmentInput(
        type: t,
        surahId: b.range.surahId!,
        fromAyah: b.range.fromValue!,
        toAyah: b.range.toValue!,
        dueDate: _dueDate,
        notes: clean(_nextNotes.text),
      ));
    }

    addNext(_nextNew, SessionType.newMemo);
    addNext(_nextReview, SessionType.review);

    final detailed = _needsEval && _detailed;
    OverallRating? rating;
    if (_needsEval) {
      final avg = _scores.reduce((a, b) => a + b) / _scores.length;
      rating = _detailed ? OverallRating.fromAverage(avg) : _rating;
    }

    final params = SaveRecitationParams(
      studentId: widget.student.id,
      sessionDate: _date,
      type: _type,
      surahId: _session.surahId!,
      fromAyah: _session.fromValue!,
      toAyah: _session.toValue!,
      status: _status,
      errorsCount: _errors,
      notes: clean(_notes.text),
      assignmentId: _assignmentId,
      rating: rating,
      quality: detailed ? _scores[0].round() : null,
      tajweed: detailed ? _scores[1].round() : null,
      pronunciation: detailed ? _scores[2].round() : null,
      fluency: detailed ? _scores[3].round() : null,
      revision: detailed ? _scores[4].round() : null,
      evalNotes: _needsEval ? clean(_evalNotes.text) : null,
      next: next,
    );

    final error = await context.read<RecitationFormCubit>().save(params);
    if (!mounted) return;
    if (error != null) {
      showSnack(context, error, error: true);
    } else {
      showSnack(context, 'تم حفظ التسميع');
      context.pop(true);
    }
  }

  Widget _nextBlockView(_NextBlock b, SessionType t) {
    return Column(
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t == SessionType.newMemo ? 'حفظ جديد' : 'مراجعة'),
          value: b.enabled,
          onChanged: _busy ? null : (v) => _toggleNext(b, t, v),
        ),
        if (b.enabled)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AyahRangeInput(
              surahs: _surahs,
              controller: b.range,
              enabled: !_busy,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final assignments = widget.ready.assignments;
    final anyNext = _nextNew.enabled || _nextReview.enabled;
    final avg = _scores.reduce((a, b) => a + b) / _scores.length;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          Card(
            child: ListTile(
              leading: InitialAvatar(name: widget.student.fullName),
              title: Text(
                widget.student.fullName,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(widget.student.groupName ?? 'بدون مجموعة'),
            ),
          ),
          const SizedBox(height: 12),

          if (assignments.isNotEmpty) ...[
            SectionCard(
              title: 'التكليف المطلوب',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final a in assignments)
                    ChoiceChip(
                      label: Text('${a.type.label}: ${a.rangeLabel}'),
                      selected: _assignmentId == a.id,
                      onSelected:
                      _busy ? null : (v) => _toggleAssignment(a, v),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          SectionCard(
            title: 'الجلسة',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: _busy ? null : _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'تاريخ التسميع',
                      suffixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(formatDate(_date)),
                  ),
                ),
                const SizedBox(height: 16),
                SegmentedButton<SessionType>(
                  segments: [
                    for (final t in SessionType.values)
                      ButtonSegment(value: t, label: Text(t.label)),
                  ],
                  selected: {_type},
                  onSelectionChanged: _busy
                      ? null
                      : (s) => setState(() => _type = s.first),
                ),
                const SizedBox(height: 16),
                AyahRangeInput(
                  surahs: _surahs,
                  controller: _session,
                  enabled: !_busy,
                ),
                const SizedBox(height: 16),
                Text('الحالة', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in SessionStatus.values)
                      ChoiceChip(
                        label: Text(s.label),
                        selected: _status == s,
                        onSelected: _busy
                            ? null
                            : (_) => setState(() => _status = s),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(child: Text('عدد الأخطاء')),
                    IconButton.outlined(
                      onPressed: _busy || _errors == 0
                          ? null
                          : () => setState(() => _errors--),
                      icon: const Icon(Icons.remove),
                    ),
                    SizedBox(
                      width: 48,
                      child: Text(
                        '$_errors',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton.outlined(
                      onPressed:
                      _busy ? null : () => setState(() => _errors++),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          if (_needsEval) ...[
            SectionCard(
              title: 'التقييم',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('تقييم سريع')),
                      ButtonSegment(value: true, label: Text('تقييم تفصيلي')),
                    ],
                    selected: {_detailed},
                    onSelectionChanged: _busy
                        ? null
                        : (s) => setState(() => _detailed = s.first),
                  ),
                  const SizedBox(height: 16),
                  if (!_detailed)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final r in OverallRating.values)
                          ChoiceChip(
                            label: Text(r.label),
                            selected: _rating == r,
                            selectedColor:
                            ratingColor(r).withValues(alpha: 0.2),
                            onSelected: _busy
                                ? null
                                : (_) => setState(() => _rating = r),
                          ),
                      ],
                    )
                  else ...[
                    for (var i = 0; i < _scoreLabels.length; i++) ...[
                      Row(
                        children: [
                          Expanded(child: Text(_scoreLabels[i])),
                          Text('${_scores[i].round()} / 10'),
                        ],
                      ),
                      Slider(
                        value: _scores[i],
                        min: 0,
                        max: 10,
                        divisions: 10,
                        label: '${_scores[i].round()}',
                        onChanged: _busy
                            ? null
                            : (v) => setState(() => _scores[i] = v),
                      ),
                    ],
                    Row(
                      children: [
                        const Text('التقدير العام: '),
                        StatusChip(
                          label: OverallRating.fromAverage(avg).label,
                          color: ratingColor(OverallRating.fromAverage(avg)),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _evalNotes,
                    enabled: !_busy,
                    maxLines: 3,
                    decoration:
                    const InputDecoration(labelText: 'ملاحظات التقييم'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          SectionCard(
            title: 'ملاحظات الجلسة',
            child: TextFormField(
              controller: _notes,
              enabled: !_busy,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'مثال: مراجعة الآيات 5 إلى 7',
              ),
            ),
          ),
          const SizedBox(height: 12),

          SectionCard(
            title: 'التكليف القادم',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'اختياري. يحل محل التكليف الحالي من نفس النوع، ويظهر للطالب في حسابه.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).hintColor,
                  ),
                ),
                _nextBlockView(_nextNew, SessionType.newMemo),
                _nextBlockView(_nextReview, SessionType.review),
                if (anyNext) ...[
                  InkWell(
                    onTap: _busy ? null : _pickDue,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'موعد التسميع القادم',
                        suffixIcon: _dueDate == null
                            ? const Icon(Icons.calendar_today_outlined)
                            : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () =>
                              setState(() => _dueDate = null),
                        ),
                      ),
                      child: Text(
                        _dueDate == null ? 'غير محدد' : formatDate(_dueDate!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nextNotes,
                    enabled: !_busy,
                    maxLines: 2,
                    decoration:
                    const InputDecoration(labelText: 'ملاحظات للطالب'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            )
                : const Text('حفظ التسميع'),
          ),
        ],
      ),
    );
  }
}