import 'package:intl/intl.dart';

/// أدوات مساعدة للتعامل مع التواريخ (يوم بلا وقت، تنسيق عربي).
extension DateX on DateTime {
  /// نفس اليوم بدون ساعة — أساس مقارنة الأيام.
  DateTime get dateOnly => DateTime(year, month, day);

  bool isSameDayAs(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// الصيغة التي يقبلها عمود `date` في PostgreSQL.
  String get isoDate => DateFormat('yyyy-MM-dd').format(this);

  /// اسم اليوم بالعربية: «الأحد».
  String get weekdayNameAr => DateFormat('EEEE', 'ar').format(this);

  /// اسم الشهر بالعربية: «نوفمبر».
  String get monthNameAr => DateFormat('MMMM', 'ar').format(this);

  /// التاريخ بصيغة «29 نوفمبر 2026» بأرقام لاتينية.
  String get fullDateAr => '$day $monthNameAr $year';
}
