import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/entities/memorization_entities.dart';

class AyahRangeController extends ChangeNotifier {
  int? surahId;
  final surahText = TextEditingController();
  final from = TextEditingController();
  final to = TextEditingController();

  int? get fromValue => int.tryParse(normalizeDigits(from.text.trim()));
  int? get toValue => int.tryParse(normalizeDigits(to.text.trim()));

  void select(Surah s) {
    surahId = s.id;
    surahText.text = s.nameAr;
    notifyListeners();
  }

  void setRange(Surah s, int fromAyah, int toAyah) {
    surahId = s.id;
    surahText.text = s.nameAr;
    from.text = '$fromAyah';
    to.text = '$toAyah';
    notifyListeners();
  }

  @override
  void dispose() {
    surahText.dispose();
    from.dispose();
    to.dispose();
    super.dispose();
  }
}

/// Searchable surah picker + from/to ayah fields, validated against the
/// surah's ayah count. Must be used inside a Form.
class AyahRangeInput extends StatelessWidget {
  final List<Surah> surahs;
  final AyahRangeController controller;
  final bool enabled;

  const AyahRangeInput({
    super.key,
    required this.surahs,
    required this.controller,
    this.enabled = true,
  });

  Surah? get _surah {
    final id = controller.surahId;
    if (id == null) return null;
    return surahs.where((s) => s.id == id).firstOrNull;
  }

  String? _validateFrom(String? v) {
    final s = _surah;
    if (s == null) return null;
    final n = int.tryParse(normalizeDigits((v ?? '').trim()));
    if (n == null || n < 1 || n > s.ayahCount) return '1 إلى ${s.ayahCount}';
    return null;
  }

  String? _validateTo(String? v) {
    final s = _surah;
    if (s == null) return null;
    final n = int.tryParse(normalizeDigits((v ?? '').trim()));
    final min = controller.fromValue ?? 1;
    if (n == null || n < min || n > s.ayahCount) {
      return '$min إلى ${s.ayahCount}';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final surah = _surah;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormField<int>(
              validator: (_) {
                final s = _surah;
                return (s == null || controller.surahText.text != s.nameAr)
                    ? 'اختر السورة من القائمة'
                    : null;
              },
              builder: (field) => DropdownMenu<int>(
                controller: controller.surahText,
                enabled: enabled,
                expandedInsets: EdgeInsets.zero,
                enableFilter: true,
                requestFocusOnTap: true,
                menuHeight: 320,
                label: const Text('السورة *'),
                errorText: field.errorText,
                dropdownMenuEntries: [
                  for (final s in surahs)
                    DropdownMenuEntry<int>(
                      value: s.id,
                      label: s.nameAr,
                      labelWidget: Text('${s.id}. ${s.nameAr}'),
                    ),
                ],
                onSelected: (id) {
                  final s = surahs.where((x) => x.id == id).firstOrNull;
                  if (s == null) return;
                  controller.select(s);
                  field.didChange(s.id);
                  field.validate();
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: controller.from,
                    enabled: enabled,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'من آية *'),
                    validator: _validateFrom,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: controller.to,
                    enabled: enabled,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'إلى آية *'),
                    validator: _validateTo,
                  ),
                ),
              ],
            ),
            if (surah != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'عدد آيات ${surah.nameAr}: ${surah.ayahCount}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).hintColor,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: enabled
                          ? () => controller.to.text = '${surah.ayahCount}'
                          : null,
                      child: const Text('إلى نهاية السورة'),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}