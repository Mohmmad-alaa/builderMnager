import 'package:sqflite/sqflite.dart';

import '../constants/app_strings.dart';
import 'app_failure.dart';

/// يحوّل أي خطأ خام إلى [AppFailure] برسالة عربية مفهومة.
AppFailure mapError(Object error) {
  if (error is AppFailure) return error;

  if (error is DatabaseException) {
    if (error.isUniqueConstraintError()) {
      return AppFailure(
        AppStrings.duplicateReport,
        kind: FailureKind.conflict,
        cause: error,
      );
    }
    return AppFailure(AppStrings.storageError, cause: error);
  }

  return AppFailure(AppStrings.genericError, cause: error);
}
