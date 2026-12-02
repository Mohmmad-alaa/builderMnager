/// صورة مرتبطة بتقرير.
///
/// حالياً [path] مسار محلي على الجهاز (الصور لا تُرفع للسحابة).
/// عند تفعيل الرفع يُخزَّن نفس الحقل مسار الملف في التخزين.
class ReportPhoto {
  const ReportPhoto({this.id, required this.path});

  final String? id;
  final String path;
}
