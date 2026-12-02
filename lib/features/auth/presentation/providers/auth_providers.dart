import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/retry_policy.dart';
import '../../../../core/providers/supabase_provider.dart';
import '../../data/repositories/supabase_auth_repository.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(ref.watch(supabaseClientProvider)),
);

/// حالة الجلسة. أول حدث يصدره Supabase هو الجلسة الحالية إن وُجدت.
final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
  retry: noAutoRetry,
);

/// المستخدم الحالي، أو null إن لم يكن مسجّلاً.
final currentUserProvider = Provider<AppUser?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.value ?? ref.watch(authRepositoryProvider).currentUser;
});
