import '../entities/app_user.dart';

/// عقد المصادقة — مستخدم واحد (المشرف).
abstract interface class AuthRepository {
  /// المستخدم الحالي إن كانت هناك جلسة محفوظة.
  AppUser? get currentUser;

  /// تدفّق تغيّرات الجلسة (تسجيل دخول/خروج/انتهاء).
  Stream<AppUser?> authStateChanges();

  Future<AppUser> signIn({required String email, required String password});

  Future<void> signOut();
}
