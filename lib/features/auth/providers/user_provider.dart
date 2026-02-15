// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:shqlee_free/data/models/user_model.dart';

// class UserNotifier extends StateNotifier<AsyncValue<UserModel?>> {
//   UserNotifier() : super(const AsyncValue.data(null));

//   void setUser(UserModel user) {
//     state = AsyncValue.data(user);
//   }

//   void logout() {
//     state = const AsyncValue.data(null);
//   }

//   // Safe role checks
//   bool get isEmployer {
//     final user = state.value;
//     return user?.accountType == 'employer';
//   }

//   bool get isProfessional {
//     final user = state.value;
//     return user?.accountType == 'professional';
//   }
// }

// final userProvider =
//     StateNotifierProvider<UserNotifier, AsyncValue<UserModel?>>(
//       (ref) => UserNotifier(),
//     );
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/data/models/user_model.dart';

class UserNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  UserNotifier() : super(const AsyncValue.data(null));
  // Add this method to fetch the latest profile from the server
  Future<void> fetchUser() async {
    state = const AsyncValue.loading();
    try {
      // Replace this with your actual API call logic
      // final user = await _userService.getProfile();
      // setUser(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  void setUser(UserModel user) {
    // BLOCK invalid account types immediately
    if (!user.isValidAccountType) {
      state = const AsyncValue.data(null);
      return;
    }
    state = AsyncValue.data(user);
  }

  void logout() {
    state = const AsyncValue.data(null);
  }

  // Safe helpers for conditional UI
  bool get isEmployer => state.value?.isEmployer ?? false;
  bool get isProfessional => state.value?.isProfessional ?? false;
}

final userProvider =
    StateNotifierProvider<UserNotifier, AsyncValue<UserModel?>>(
      (ref) => UserNotifier(),
    );

/// 🔥 SINGLE SOURCE OF TRUTH FOR ROUTING
final accountTypeProvider = Provider<String?>((ref) {
  final user = ref.watch(userProvider).value;
  if (user == null || !user.isValidAccountType) return null;
  return user.accountType; // 'employer' | 'professional'
});
