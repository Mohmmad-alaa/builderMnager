import '../../domain/entities/building.dart';

/// تمثيل صف جدول `buildings` وتحويله من/إلى JSON.
class BuildingModel extends Building {
  const BuildingModel({
    required super.id,
    required super.name,
    required super.floorsCount,
    required super.createdAt,
  });

  factory BuildingModel.fromJson(Map<String, dynamic> json) => BuildingModel(
    id: json['id'] as String,
    name: json['name'] as String,
    floorsCount: (json['floors_count'] as num).toInt(),
    createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
  );
}
