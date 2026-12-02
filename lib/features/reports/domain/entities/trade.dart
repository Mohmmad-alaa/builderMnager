/// المهن المسموحة — القيم تطابق القيد `check` في جدول `report_workers`.
enum Trade {
  builder('builder', 'بنّاء'),
  blacksmith('blacksmith', 'حدّاد'),
  carpenter('carpenter', 'نجّار'),
  electrician('electrician', 'كهربائي'),
  assistant('assistant', 'مساعد'),
  other('other', 'أخرى');

  const Trade(this.dbValue, this.label);

  /// القيمة المخزّنة في قاعدة البيانات.
  final String dbValue;

  /// الاسم المعروض بالعربية.
  final String label;

  static Trade fromDb(String value) => values.firstWhere(
    (trade) => trade.dbValue == value,
    orElse: () => Trade.other,
  );
}
