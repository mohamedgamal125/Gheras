/// Weekdays use the database convention: 0 = Sunday ... 6 = Saturday.
const List<String> weekdayNames = [
  'الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت',
];

/// Display order: the Egyptian week starts on Saturday.
const List<int> weekOrder = [6, 0, 1, 2, 3, 4, 5];

String formatDays(List<int> days) {
  final sorted = [...days]
    ..sort((a, b) => weekOrder.indexOf(a).compareTo(weekOrder.indexOf(b)));
  return sorted.map((d) => weekdayNames[d]).join(' و');
}

String formatMinutes(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  final h12 = h % 12 == 0 ? 12 : h % 12;
  final suffix = h >= 12 ? 'م' : 'ص';
  return '$h12:${m.toString().padLeft(2, '0')} $suffix';
}

String formatMoney(double amount) {
  final v = amount == amount.roundToDouble()
      ? amount.toStringAsFixed(0)
      : amount.toStringAsFixed(2);
  return '$v جنيه';
}

String formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

/// Converts Arabic-Indic digits to western digits so parsing and search work.
String normalizeDigits(String input) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final sb = StringBuffer();
  for (final r in input.runes) {
    final c = String.fromCharCode(r);
    final i = arabic.indexOf(c);
    sb.write(i >= 0 ? i.toString() : c);
  }
  return sb.toString().replaceAll('٫', '.');



}
const List<String> monthNames = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

String monthLabel(DateTime d) => '${monthNames[d.month - 1]} ${d.year}';