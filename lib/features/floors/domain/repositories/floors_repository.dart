import '../../../../core/utils/month_range.dart';
import '../entities/floor.dart';
import '../entities/floor_monthly_summary.dart';

abstract interface class FloorsRepository {
  /// طوابق العمارة مرتبة تصاعدياً (0 = الأرضي).
  Future<List<Floor>> fetchFloors(String buildingId);

  /// ملخصات الشهر مفهرسة بـ `floorId` لتسهيل القراءة في الواجهة.
  Future<Map<String, FloorMonthlySummary>> fetchMonthlySummaries({
    required String buildingId,
    required MonthRange month,
  });
}
