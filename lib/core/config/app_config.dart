/// إعدادات الاتصال بخادم Supabase.
///
/// القيم تُمرَّر وقت التشغيل ولا تُكتب داخل الكود:
///   flutter run --dart-define-from-file=env.json
///
/// انسخ `env.example.json` إلى `env.json` وضع فيه بيانات مشروعك.
class AppConfig {
  const AppConfig._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// المفتاح العام (Publishable key). ندعم الاسم القديم anon key أيضاً.
  static const String _publishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  static const String _anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static String get supabaseKey =>
      _publishableKey.isNotEmpty ? _publishableKey : _anonKey;

  /// هل تم تمرير بيانات الاتصال؟ إن لم تُمرَّر يعمل التطبيق
  /// في وضع محدود ويظهر تنبيه بدل الانهيار.
  static bool get isConfigured =>
      supabaseUrl.trim().isNotEmpty && supabaseKey.trim().isNotEmpty;
}
