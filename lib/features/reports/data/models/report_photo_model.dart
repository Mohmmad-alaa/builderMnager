import '../../domain/entities/report_photo.dart';

class ReportPhotoModel extends ReportPhoto {
  const ReportPhotoModel({super.id, required super.path});

  /// عمود قاعدة البيانات اسمه `url`؛ نقرأ منه المسار المحلي.
  factory ReportPhotoModel.fromJson(Map<String, dynamic> json) =>
      ReportPhotoModel(
        id: json['id'] as String?,
        path: json['url'] as String,
      );
}
