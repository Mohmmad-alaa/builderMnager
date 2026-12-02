/// سياسة إعادة المحاولة للـ Providers.
///
/// Riverpod 3 يعيد المحاولة تلقائياً عند فشل أي Provider، وهذا يخفي الخطأ
/// عن المستخدم ويكرّر طلبات الشبكة. نُعطّلها هنا ليعرض التطبيق الخطأ
/// مع زر «إعادة المحاولة».
Duration? noAutoRetry(int retryCount, Object error) => null;
