import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_strings.dart';
import 'app_failure.dart';

/// يحوّل أي خطأ خام إلى [AppFailure] برسالة عربية مفهومة.
AppFailure mapError(Object error) {
  if (error is AppFailure) return error;

  // أخطاء الشبكة تصل بأشكال مختلفة حسب الطبقة التي فشلت.
  // تمييزها ضروري: المستودعات تعتمد عليه للرجوع إلى النسخة المحلية.
  if (error is SocketException ||
      error is ClientException ||
      error is TimeoutException) {
    return AppFailure(
      AppStrings.networkError,
      kind: FailureKind.network,
      cause: error,
    );
  }

  if (error is AuthException) {
    return AppFailure(
      _authMessage(error),
      kind: FailureKind.auth,
      cause: error,
    );
  }

  if (error is PostgrestException) {
    return _postgrestMessage(error);
  }

  return AppFailure(AppStrings.genericError, cause: error);
}

String _authMessage(AuthException error) {
  final message = error.message.toLowerCase();

  if (message.contains('invalid login credentials')) {
    return AppStrings.invalidLogin;
  }
  if (message.contains('email not confirmed')) {
    return AppStrings.emailNotConfirmed;
  }
  if (message.contains('rate limit') || message.contains('too many')) {
    return AppStrings.tooManyAttempts;
  }
  if (error.statusCode == '401') return AppStrings.invalidLogin;

  return AppStrings.genericError;
}

AppFailure _postgrestMessage(PostgrestException error) {
  switch (error.code) {
    // انتهاك قيد التفرّد: تقرير مكرّر لنفس اليوم.
    case '23505':
      return AppFailure(
        AppStrings.duplicateReport,
        kind: FailureKind.conflict,
        cause: error,
      );
    // لا صلاحية (RLS) أو جلسة منتهية.
    case '42501':
      return AppFailure(
        AppStrings.permissionDenied,
        kind: FailureKind.permission,
        cause: error,
      );
    // طلب صف واحد ولم يوجد.
    case 'PGRST116':
      return AppFailure(
        AppStrings.notFound,
        kind: FailureKind.notFound,
        cause: error,
      );
    default:
      return AppFailure(AppStrings.genericError, cause: error);
  }
}
