import 'date_x.dart';

/// شهر كامل: من أول يوم إلى آخر يوم.
///
/// كائن ثابت القيمة (value object) يُستخدم كوسيط للـ Providers، لذلك له
/// `==` و`hashCode` حتى لا يُعاد جلب البيانات بلا داعٍ.
class MonthRange {
  MonthRange(DateTime date) : start = DateTime(date.year, date.month);

  /// أول يوم في الشهر (00:00).
  final DateTime start;

  /// آخر يوم في الشهر.
  DateTime get end => DateTime(start.year, start.month + 1, 0);

  MonthRange get previous => MonthRange(DateTime(start.year, start.month - 1));
  MonthRange get next => MonthRange(DateTime(start.year, start.month + 1));

  /// كل أيام الشهر بالترتيب.
  List<DateTime> get days => List.generate(
    end.day,
    (index) => DateTime(start.year, start.month, index + 1),
  );

  bool contains(DateTime date) =>
      date.year == start.year && date.month == start.month;

  /// اسم الشهر مع السنة: «نوفمبر 2026».
  String get label => '${start.monthNameAr} ${start.year}';

  @override
  bool operator ==(Object other) => other is MonthRange && other.start == start;

  @override
  int get hashCode => start.hashCode;

  @override
  String toString() => label;
}
