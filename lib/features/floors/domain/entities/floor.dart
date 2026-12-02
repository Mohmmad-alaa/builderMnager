/// طابق داخل عمارة. الرقم 0 هو الطابق الأرضي.
class Floor {
  const Floor({
    required this.id,
    required this.buildingId,
    required this.number,
  });

  final String id;
  final String buildingId;
  final int number;
}
