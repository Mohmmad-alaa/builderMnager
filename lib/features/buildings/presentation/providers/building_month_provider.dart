import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/month_range.dart';

/// الشهر المعروض في شاشة المجسّم.
///
/// يعيش طالما الشاشة موجودة (autoDispose)، فيبقى الاختيار ثابتاً عند
/// الانتقال إلى شاشة الطابق والعودة.
class BuildingMonthController extends Notifier<MonthRange> {
  @override
  MonthRange build() => MonthRange(DateTime.now());

  void previous() => state = state.previous;

  void next() => state = state.next;

  void select(MonthRange month) => state = month;
}

final buildingMonthProvider =
    NotifierProvider<BuildingMonthController, MonthRange>(
      BuildingMonthController.new,
      isAutoDispose: true,
    );
