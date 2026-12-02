import 'package:flutter/material.dart';

/// ألوان التطبيق، وفيها سلّم لون الإنجاز المستخدم في مجسّم العمارة.
class AppColors {
  const AppColors._();

  /// اللون الأساسي للهوية (أخضر بناء).
  static const Color seed = Color(0xFF2E7D32);

  static const Color background = Color(0xFFF6F7F6);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE2E6E3);

  /// طابق بلا أي عمل مسجّل.
  static const Color progressNone = Color(0xFFDCE1DE);

  /// بداية سلّم الإنجاز (إنجاز منخفض).
  static const Color progressLight = Color(0xFFA8D5B5);

  /// نهاية سلّم الإنجاز (إنجاز عالٍ).
  static const Color progressDark = Color(0xFF1B5E20);

  /// لون مؤشر التقارير غير المزامنة.
  static const Color unsynced = Color(0xFFEF6C00);

  static const Color danger = Color(0xFFC62828);

  /// يعيد لون الطابق حسب نسبة الإنجاز الشهرية:
  /// 0 = رمادي (لا يوجد عمل)، و100 = أخضر غامق.
  static Color progressColor(num percent) {
    final value = percent.clamp(0, 100).toDouble();
    if (value <= 0) return progressNone;

    // easeIn يُبقي النسب المنخفضة فاتحة ويُغمّق بسرعة عند الاقتراب من 100.
    final t = Curves.easeIn.transform(value / 100);
    return Color.lerp(progressLight, progressDark, t) ?? progressLight;
  }

  /// لون النص المناسب فوق لون الطابق.
  static Color onProgressColor(num percent) =>
      percent.clamp(0, 100) >= 55 ? Colors.white : const Color(0xFF1F2A22);
}
