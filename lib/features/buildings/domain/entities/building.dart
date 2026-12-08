/// عمارة تحت الإنشاء.
class Building {
  const Building({
    required this.id,
    required this.name,
    required this.floorsCount,
    this.basementsCount = 0,
    required this.createdAt,
  });

  final String id;
  final String name;

  /// عدد الطوابق فوق الأرض؛ أرقامها تبدأ من 0 (الأرضي).
  final int floorsCount;

  /// عدد الأقبية تحت الأرض؛ أرقامها -1، -2، …
  final int basementsCount;

  final DateTime createdAt;

  /// إجمالي المستويات المعروضة في المجسّم (فوق وتحت الأرض).
  int get totalLevels => floorsCount + basementsCount;
}
