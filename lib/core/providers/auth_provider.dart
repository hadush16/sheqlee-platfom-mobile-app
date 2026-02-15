// // final authProvider = Provider((ref) => AuthNotifier(ref));
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:shqlee_free/core/network/network_provider.dart';
// import 'package:shqlee_free/features/auth/providers/user_provider.dart';

// // 1. Remove 'none'. Use null to represent "logged out"
// // enum UserRole { professional, company, none }

// // // 2. Make the provider nullable (starts at null)
// // final userRoleProvider = StateProvider<UserRole?>((ref) => UserRole.none);

// class AuthNotifier {
//   final Ref ref;
//   AuthNotifier(this.ref);

//   Future<bool> logout() async {
//     try {
//       final client = ref.read(httpClientProvider);

//       // Perform GET request
//       final result = await client.get('/auth/logout');

//       // Check for success status from your backend controller
//       if (result['status'] == 'success') {
//         _clearAllState();
//         return true;
//       }

//       // If backend call finished but didn't return 'success',
//       // we still force a local logout for safety
//       _clearAllState();
//       return true;
//     } catch (e) {
//       // Even if network fails, we must clear local state
//       _clearAllState();
//       return true;
//     }
//   }

//   void _clearAllState() {
//     // Set role to null instead of UserRole.none
//     //ref.read(userRoleProvider.notifier).state = null;

//     // Clear user data
//     ref.invalidate(userProvider);

//     // If your network provider has a token clear method, call it here:
//     // ref.read(httpClientProvider).clearToken();
//   }
// }

// final authProvider = Provider((ref) => AuthNotifier(ref));
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/core/network/network_provider.dart';
import 'package:shqlee_free/features/auth/providers/user_provider.dart';

final authProvider = Provider((ref) => AuthNotifier(ref));

class AuthNotifier {
  final Ref ref;
  AuthNotifier(this.ref);

  Future<bool> logout() async {
    try {
      final client = ref.read(httpClientProvider);
      // Call backend logout if needed
      await client.get('/auth/logout');
    } catch (_) {
      // ignore network errors during logout
    }
    _clearAll();
    return true;
  }

  void _clearAll() {
    // Clear all user state
    ref.invalidate(userProvider);
  }
}
