/// مستخدم التطبيق — بلا اعتماد على نوع Supabase في طبقة الـ domain.
class AppUser {
  const AppUser({required this.id, this.email});

  final String id;
  final String? email;

  @override
  bool operator ==(Object other) => other is AppUser && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
