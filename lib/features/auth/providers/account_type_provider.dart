import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'user_provider.dart';

/// 🔥 SINGLE SOURCE OF TRUTH FOR ROUTING
final accountTypeProvider = Provider<String?>((ref) {
  final user = ref.watch(userProvider).value;

  if (user == null) return null;
  if (!user.isValidAccountType) return null;

  return user.accountType; // 'employer' | 'professional'
});
