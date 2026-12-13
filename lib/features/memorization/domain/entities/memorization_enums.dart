enum SessionType {
  newMemo('new', 'حفظ جديد'),
  review('review', 'مراجعة');

  const SessionType(this.db, this.label);
  final String db;
  final String label;

  static SessionType fromDb(String v) =>
      values.firstWhere((e) => e.db == v, orElse: () => SessionType.newMemo);
}

enum SessionStatus {
  done('done', 'تم التسميع'),
  notDone('not_done', 'لم يتم التسميع'),
  needsRepeat('needs_repeat', 'يحتاج إعادة'),
  mastered('mastered', 'تم الإتقان');

  const SessionStatus(this.db, this.label);
  final String db;
  final String label;

  static SessionStatus fromDb(String v) =>
      values.firstWhere((e) => e.db == v, orElse: () => SessionStatus.done);
}

enum OverallRating {
  excellent('excellent', 'ممتاز'),
  veryGood('very_good', 'جيد جدًا'),
  good('good', 'جيد'),
  needsImprovement('needs_improvement', 'يحتاج تحسين');

  const OverallRating(this.db, this.label);
  final String db;
  final String label;

  static OverallRating fromDb(String v) => values
      .firstWhere((e) => e.db == v, orElse: () => OverallRating.good);

  static OverallRating fromAverage(double avg) {
    if (avg >= 9) return excellent;
    if (avg >= 7.5) return veryGood;
    if (avg >= 6) return good;
    return needsImprovement;
  }
}