import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';

/// عميل Supabase الوحيد في التطبيق.
///
/// يُقرأ فقط بعد نجاح التهيئة في `main()`، وإلا نرمي خطأً واضحاً
/// بدل انهيار غامض داخل `Supabase.instance`.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  if (!AppConfig.isConfigured) {
    throw StateError('لم يتم ضبط SUPABASE_URL و SUPABASE_PUBLISHABLE_KEY');
  }
  return Supabase.instance.client;
});
