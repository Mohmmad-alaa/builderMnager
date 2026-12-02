/// كل نصوص الواجهة العربية في مكان واحد.
///
/// الهدف: عدم كتابة نص عربي داخل الودجات، وتسهيل تعديل الصياغة لاحقاً.
class AppStrings {
  const AppStrings._();

  // عام
  static const String appTitle = 'تقارير البناء';
  static const String loading = 'جارٍ التحميل...';
  static const String retry = 'إعادة المحاولة';
  static const String save = 'حفظ';
  static const String cancel = 'إلغاء';
  static const String delete = 'حذف';
  static const String genericError = 'حدث خطأ غير متوقع، حاول مرة أخرى';
  static const String offlineBanner = 'لا يوجد اتصال بالإنترنت — التعديلات تُحفظ محلياً';
  static const String unsynced = 'غير مزامن';
  static const String synced = 'تمت المزامنة';
  static const String syncNow = 'مزامنة الآن';
  static const String syncInProgress = 'جارٍ المزامنة...';

  // تسجيل الدخول
  static const String login = 'تسجيل الدخول';
  static const String email = 'البريد الإلكتروني';
  static const String password = 'كلمة المرور';
  static const String logout = 'تسجيل الخروج';

  // العمارات
  static const String buildingsTitle = 'العمارات';
  static const String addBuilding = 'إضافة عمارة';
  static const String buildingName = 'اسم العمارة';
  static const String floorsCount = 'عدد الطوابق';
  static const String buildingsEmpty = 'لا توجد عمارات بعد';
  static const String buildingsEmptyHint = 'ابدأ بإضافة عمارة جديدة لمتابعة العمل فيها';

  /// صيغة الجمع العربية: «طابق واحد»، «طابقان»، «5 طوابق»، «12 طابقاً».
  static String floorsLabel(int count) => _arabicPlural(
    count,
    one: 'طابق واحد',
    two: 'طابقان',
    few: 'طوابق',
    many: 'طابقاً',
  );

  static String daysLabel(int count) => _arabicPlural(
    count,
    one: 'يوم واحد',
    two: 'يومان',
    few: 'أيام',
    many: 'يوماً',
  );

  static String workersLabel(int count) => _arabicPlural(
    count,
    one: 'عامل واحد',
    two: 'عاملان',
    few: 'عمال',
    many: 'عاملاً',
  );

  static String _arabicPlural(
    int count, {
    required String one,
    required String two,
    required String few,
    required String many,
  }) {
    if (count == 1) return one;
    if (count == 2) return two;
    if (count >= 3 && count <= 10) return '$count $few';
    return '$count $many';
  }


  // الطوابق
  static const String groundFloor = 'الطابق الأرضي';
  static String floorNumber(int number) => 'الطابق $number';

  // الملخص الشهري
  static const String monthlySummary = 'ملخص الشهر';
  static const String progress = 'نسبة الإنجاز';
  static const String workDays = 'أيام العمل';
  static const String totalWorkers = 'مجموع العمال';
  static const String previousMonth = 'الشهر السابق';
  static const String nextMonth = 'الشهر التالي';
  static const String noWorkThisMonth = 'لا يوجد عمل مسجّل هذا الشهر';

  // التقرير اليومي
  static const String dailyReports = 'التقارير اليومية';
  static const String dailyReport = 'التقرير اليومي';
  static const String addReport = 'إضافة تقرير';
  static const String editReport = 'تعديل التقرير';
  static const String noReportForDay = 'لا يوجد تقرير';
  static const String reportDate = 'التاريخ';
  static const String workDone = 'الأعمال المنفذة';
  static const String progressPercent = 'نسبة الإنجاز';
  static const String workersByTrade = 'عدد العمال حسب المهنة';
  static const String notes = 'ملاحظات';
  static const String photos = 'الصور';
  static const String addPhoto = 'إضافة صورة';
  static const String total = 'المجموع';

  // رسائل الأخطاء
  static const String networkError = 'تعذّر الاتصال بالإنترنت. تحقّق من الشبكة وحاول مرة أخرى';
  static const String sessionExpired = 'انتهت الجلسة. سجّل الدخول من جديد';
  static const String invalidLogin = 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
  static const String emailNotConfirmed = 'لم يتم تأكيد البريد الإلكتروني بعد';
  static const String tooManyAttempts = 'محاولات كثيرة. انتظر قليلاً ثم أعد المحاولة';
  static const String duplicateReport = 'يوجد تقرير لهذا اليوم بالفعل';
  static const String notFound = 'لم يتم العثور على البيانات المطلوبة';
  static const String permissionDenied = 'لا تملك صلاحية لهذا الإجراء';
  static const String missingConfig =
      'لم يتم ضبط بيانات الاتصال بقاعدة البيانات.\n'
      'مرّر SUPABASE_URL و SUPABASE_PUBLISHABLE_KEY عند التشغيل.';

  // رسائل التأكيد
  static const String confirm = 'تأكيد';
  static const String deleteReportQuestion = 'هل تريد حذف تقرير هذا اليوم؟';
  static const String deleteReportHint = 'لا يمكن التراجع عن الحذف.';
  static const String logoutQuestion = 'هل تريد تسجيل الخروج؟';
  static const String savedSuccessfully = 'تم حفظ التقرير';
  static const String deletedSuccessfully = 'تم حذف التقرير';
  static const String noWork = 'لا يوجد عمل';
  static const String highProgress = 'إنجاز عالٍ';
  static const String noFloors = 'لا توجد طوابق لهذه العمارة';
  static const String floorsHelper =
      'يُنشأ الطابق الأرضي (0) تلقائياً، ثم 1، 2… حتى آخر طابق.';
  static const String floorsTooMany = 'الحد الأقصى 100 طابق';
  static const String loginSubtitle = 'سجّل الدخول لمتابعة تقارير البناء';
  static const String removePhoto = 'حذف الصورة';

  // رسائل التحقق
  static const String requiredField = 'هذا الحقل مطلوب';
  static const String invalidNumber = 'أدخل رقماً صحيحاً';
  static const String invalidEmail = 'أدخل بريداً إلكترونياً صحيحاً';
  static const String floorsMustBePositive = 'عدد الطوابق يجب أن يكون 1 على الأقل';
}
