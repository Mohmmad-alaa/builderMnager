import '../constants/app_strings.dart';

/// أنواع الأخطاء التي تتعامل معها الواجهة.
enum FailureKind { network, auth, permission, notFound, conflict, unknown }

/// خطأ موحّد تصلح رسالته للعرض المباشر للمستخدم بالعربية.
///
/// كل طبقة البيانات تُحوّل الأخطاء الخام (PostgrestException, SocketException…)
/// إلى [AppFailure] حتى لا تعرف الواجهة شيئاً عن تفاصيل الخادم.
class AppFailure implements Exception {
  const AppFailure(
    this.message, {
    this.kind = FailureKind.unknown,
    this.cause,
  });

  final String message;
  final FailureKind kind;

  /// الخطأ الأصلي — للتصحيح والتسجيل فقط، لا يُعرض للمستخدم.
  final Object? cause;

  @override
  String toString() => message;
}

/// رسالة عربية جاهزة للعرض من أي خطأ.
String messageOf(Object error) =>
    error is AppFailure ? error.message : AppStrings.genericError;
