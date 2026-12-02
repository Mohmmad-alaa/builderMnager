/// عمارة تحت الإنشاء.
class Building {
  const Building({
    required this.id,
    required this.name,
    required this.floorsCount,
    required this.createdAt,
  });

  final String id;
  final String name;

  /// عدد الطوابق؛ أرقام الطوابق تبدأ من 0 (الأرضي).
  final int floorsCount;

  final DateTime createdAt;
}
