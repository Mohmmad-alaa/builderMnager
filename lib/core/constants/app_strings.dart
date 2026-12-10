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

  // العمارات
  static const String buildingsTitle = 'العمارات';
  static const String addBuilding = 'إضافة عمارة';
  static const String buildingName = 'اسم العمارة';
  static const String floorsCount = 'عدد الطوابق';
  static const String buildingsEmpty = 'لا توجد عمارات بعد';
  static const String buildingsEmptyHint = 'ابدأ بإضافة عمارة جديدة لمتابعة العمل فيها';
  static const String noBuildingsInPanel = 'لا عمارات';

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

  // الطوابق والأقبية
  static const String groundFloor = 'الطابق الأرضي';
  static const String groundLine = 'منسوب الأرض';
  static String floorNumber(int number) => 'الطابق $number';

  static const String basementsCount = 'عدد الأقبية (تحت الأرض)';
  static const String basementsHelper =
      'الأقبية تُرقَّم -1، -2… وتظهر أسفل منسوب الأرض. اتركه 0 إن لم يكن هناك قبو.';
  static const String basementsTooMany = 'الحد الأقصى 20 قبو';

  static const List<String> _basementOrdinals = [
    'الأول',
    'الثاني',
    'الثالث',
    'الرابع',
    'الخامس',
    'السادس',
    'السابع',
    'الثامن',
    'التاسع',
    'العاشر',
  ];

  /// «القبو الأول»، «القبو الثاني»…
  static String basementLabel(int index) {
    if (index >= 1 && index <= _basementOrdinals.length) {
      return 'القبو ${_basementOrdinals[index - 1]}';
    }
    return 'القبو $index';
  }

  /// اسم أي مستوى: قبو (سالب)، أرضي (0)، أو طابق.
  static String floorLabel(int number) {
    if (number > 0) return floorNumber(number);
    if (number == 0) return groundFloor;
    return basementLabel(-number);
  }

  // الملخص الشهري
  static const String monthlySummary = 'ملخص الشهر';
  static const String progress = 'نسبة الإنجاز';
  static const String workDays = 'أيام العمل';
  static const String totalWorkers = 'مجموع العمال';
  static const String previousMonth = 'الشهر السابق';
  static const String nextMonth = 'الشهر التالي';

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
  static const String duplicateReport = 'يوجد تقرير لهذا اليوم بالفعل';
  static const String storageError = 'تعذّر الوصول إلى البيانات المحفوظة على الجهاز';

  // رسائل التأكيد
  static const String confirm = 'تأكيد';
  static const String deleteReportQuestion = 'هل تريد حذف تقرير هذا اليوم؟';
  static const String deleteReportHint = 'لا يمكن التراجع عن الحذف.';
  static const String savedSuccessfully = 'تم حفظ التقرير';
  static const String deletedSuccessfully = 'تم حذف التقرير';
  static const String noWork = 'لا يوجد عمل';
  static const String highProgress = 'إنجاز عالٍ';
  static const String noFloors = 'لا توجد طوابق لهذه العمارة';

  /// ملاحظة أسفل المجسّم: الطابق قد يضم أكثر من شقة.
  static const String floorMayHaveApartments =
      'كل طابق قد يحتوي على عدة شقق، والنسبة المعروضة متوسط إنجازها.';

  static const String floorsHelper =
      'الطوابق تُرقَّم 0 للأرضي ثم 1، 2… حتى آخر طابق.';
  static const String floorsTooMany = 'الحد الأقصى 100 طابق';
  static const String removePhoto = 'حذف الصورة';

  // رسائل التحقق
  static const String requiredField = 'هذا الحقل مطلوب';
  static const String fillRequiredFields = 'أكمل الحقول المطلوبة أولاً';
  static const String invalidNumber = 'أدخل رقماً صحيحاً';
  static const String floorsMustBePositive = 'عدد الطوابق يجب أن يكون 1 على الأقل';
}
