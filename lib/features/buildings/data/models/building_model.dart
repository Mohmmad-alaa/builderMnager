import '../../domain/entities/building.dart';

/// تمثيل صف جدول `buildings` في SQLite.
class BuildingModel extends Building {
  const BuildingModel({
    required super.id,
    required super.name,
    required super.floorsCount,
    super.basementsCount,
    required super.createdAt,
  });
}
