// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:shqlee_free/core/network/network_provider.dart';
// import 'package:shqlee_free/data/models/user_model.dart';
// import 'package:shqlee_free/features/auth/providers/user_provider.dart';

// class LoginState {
//   final String email;
//   final String password;
//   final bool isLoading;
//   final bool obscure;
//   final String? error;

//   const LoginState({
//     this.email = '',
//     this.password = '',
//     this.isLoading = false,
//     this.obscure = true,
//     this.error,
//   });

//   LoginState copyWith({
//     String? email,
//     String? password,
//     bool? isLoading,
//     bool? obscure,
//     String? error,
//   }) {
//     return LoginState(
//       email: email ?? this.email,
//       password: password ?? this.password,
//       isLoading: isLoading ?? this.isLoading,
//       obscure: obscure ?? this.obscure,
//       error: error,
//     );
//   }
// }

// /// =======================
// /// NOTIFIER (LOGIC ONLY)
// /// =======================
// class LoginNotifier extends StateNotifier<LoginState> {
//   final Ref ref;
//   LoginNotifier(this.ref) : super(const LoginState());

//   void setEmail(String value) {
//     state = state.copyWith(email: value, error: null);
//   }

//   void setPassword(String value) {
//     state = state.copyWith(password: value, error: null);
//   }

//   void toggleObscure() {
//     state = state.copyWith(obscure: !state.obscure);
//   }

//   Future<bool> login() async {
//     state = state.copyWith(isLoading: true, error: null);

//     try {
//       // 1. Read the new http client provider
//       final client = ref.read(httpClientProvider);

//       // 2. Use client.post which returns a Map
//       final result = await client.post('/auth/login', {
//         'email': state.email.trim(),
//         'password': state.password,
//       });

//       if (result['success'] == true) {
//         final responseData = result['data'];
//         final userData = responseData['user'] ?? responseData['data'];

//         final loggedInUser = UserModel.fromJson(userData);
//         ref.read(userProvider.notifier).setUser(loggedInUser);
//         return true;
//       } else {
//         // 3. Handled error from your client (stops the freeze)
//         state = state.copyWith(
//           error: result['message'] ?? "Incorrect credentials",
//         );
//         return false;
//       }
//     } catch (e) {
//       state = state.copyWith(error: "Connection error");
//       return false;
//     } finally {
//       state = state.copyWith(isLoading: false);
//     }
//   }
// }

// final loginProvider = StateNotifierProvider<LoginNotifier, LoginState>(
//   (ref) => LoginNotifier(ref),
// );
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/core/network/network_provider.dart';
import 'package:shqlee_free/data/models/user_model.dart';
import 'package:shqlee_free/features/auth/providers/user_provider.dart';

class LoginState {
  final String email;
  final String password;
  final bool isLoading;
  final bool obscure;
  final String? error;

  const LoginState({
    this.email = '',
    this.password = '',
    this.isLoading = false,
    this.obscure = true,
    this.error,
  });

  LoginState copyWith({
    String? email,
    String? password,
    bool? isLoading,
    bool? obscure,
    String? error,
  }) {
    return LoginState(
      email: email ?? this.email,
      password: password ?? this.password,
      isLoading: isLoading ?? this.isLoading,
      obscure: obscure ?? this.obscure,
      error: error,
    );
  }
}

class LoginNotifier extends StateNotifier<LoginState> {
  final Ref ref;
  LoginNotifier(this.ref) : super(const LoginState());

  void setEmail(String value) =>
      state = state.copyWith(email: value, error: null);
  void setPassword(String value) =>
      state = state.copyWith(password: value, error: null);
  void toggleObscure() => state = state.copyWith(obscure: !state.obscure);

  /// 🔥 Returns true if login succeeds AND accountType is valid

  Future<bool> login() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final client = ref.read(httpClientProvider);

      final result = await client.post('/auth/login', {
        'email': state.email.trim(),
        'password': state.password,
      });

      if (result['success'] == true) {
        // result['data'] is the full Map from Postman (containing status, token, and data)
        final backendResponse = result['data'];

        // ✅ FIX: Pass the WHOLE response, not just userData
        // This allows UserModel to find the 'token' key
        final user = UserModel.fromJson(backendResponse);

        print("DEBUG: User Account Type is: ${user.accountType}");
        print("DEBUG: Token exists in Model: ${user.token != null}");

        if (!user.isValidAccountType) {
          state = state.copyWith(
            error: "Invalid account type", // Be specific for debugging
            isLoading: false,
          );
          return false;
        }

        ref.read(userProvider.notifier).setUser(user);
        state = state.copyWith(isLoading: false);
        return true;
      }

      state = state.copyWith(
        error: result['message'] ?? "Incorrect credentials",
        isLoading: false,
      );
      return false;
    } catch (e) {
      print("LOGIN ERROR: $e");
      state = state.copyWith(error: "Connection error", isLoading: false);
      return false;
    }
  }
  //  Future<bool> login() async {
  //   state = state.copyWith(isLoading: true, error: null);

  //   try {
  //     final client = ref.read(httpClientProvider);

  //     final result = await client.post('/auth/login', {
  //       'email': state.email.trim(),
  //       'password': state.password,
  //     });

  //     if (result['success'] == true) {
  //       // ✅ FIX: unwrap backend response properly
  //       final backend = result['data'];
  //       final userData = backend['data']?['user'];

  //       if (userData == null) {
  //         state = state.copyWith(
  //           error: "Incorrect credentials",
  //           isLoading: false,
  //         );
  //         return false;
  //       }

  //       final user = UserModel.fromJson(userData);

  //       print("DEBUG: User Account Type is: ${user.accountType}");

  //       // 🚫 HARD BLOCK invalid account types
  //       if (!user.isValidAccountType) {
  //         state = state.copyWith(
  //           error: "Incorrect credentials",
  //           isLoading: false,
  //         );
  //         return false;
  //       }

  //       ref.read(userProvider.notifier).setUser(user);

  //       state = state.copyWith(isLoading: false);
  //       return true;
  //     }

  //     state = state.copyWith(
  //       error: "Incorrect credentials",
  //       isLoading: false,
  //     );
  //     return false;
  //   } catch (e) {
  //     print("LOGIN ERROR: $e");
  //     state = state.copyWith(
  //       error: "Connection error",
  //       isLoading: false,
  //     );
  //     return false;
  //   }
  // }
}

final loginProvider = StateNotifierProvider<LoginNotifier, LoginState>(
  (ref) => LoginNotifier(ref),
);
