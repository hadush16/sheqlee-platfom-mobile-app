import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/core/network/network_provider.dart';

class AuthService {
  final AppNetworkClient _client;

  AuthService(this._client);
  // auth_service.dart

  Future<void> register(Map<String, dynamic> data, bool isCompany) async {
    final String path = isCompany ? "/auth/company-register" : "/auth/signup";

    final response = await _client.post(path, data);

    // Normalizing the check because Company uses 'success' and Professional uses 'status'
    bool isSuccessful = false;
    if (isCompany) {
      isSuccessful = response['success'] == true;
    } else {
      isSuccessful = response['status'] == 'success';
    }

    if (!isSuccessful) {
      throw response['message'] ?? "Registration failed";
    }

    // OPTIONAL: If your app uses a Token for authentication,
    // you should save it here before returning.
    if (response['token'] != null) {
      // Save token to Secure Storage/SharedPreferences
      // await storage.write(key: 'token', value: response['token']);
    }
  }

  // Future<void> register(Map<String, dynamic> data, bool isCompany) async {
  //   // 1. Choose the path based on user type
  //   final String path = isCompany ? "/auth/company-register" : "/auth/signup";

  //   // 2. Use the shared network client
  //   final result = await _client.post(path, data);

  //   // 3. Handle the result
  //   if (result['success'] == false) {
  //     // Throw the error message so your UI can catch it in a SnackBar
  //     throw result['message'];
  //   }

  //   // Success: return or handle navigation logic
  // }
}

// Provider for the service
final authServiceProvider = Provider((ref) {
  final client = ref.watch(httpClientProvider);
  return AuthService(client);
});
