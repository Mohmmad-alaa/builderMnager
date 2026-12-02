import '../../domain/entities/floor.dart';

class FloorModel extends Floor {
  const FloorModel({
    required super.id,
    required super.buildingId,
    required super.number,
  });

  factory FloorModel.fromJson(Map<String, dynamic> json) => FloorModel(
    id: json['id'] as String,
    buildingId: json['building_id'] as String,
    number: (json['number'] as num).toInt(),
  );
}
