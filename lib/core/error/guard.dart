import 'failure_mapper.dart';

/// ينفّذ عملية قد تفشل ويحوّل أي خطأ إلى AppFailure.
///
/// يُستخدم في كل دوال الـ Repositories حتى تبقى معالجة الأخطاء في مكان واحد.
Future<T> guardAsync<T>(Future<T> Function() action) async {
  try {
    return await action();
  } catch (error) {
    throw mapError(error);
  }
}
