// import 'dart:convert';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:http/http.dart' as http;

// class AppNetworkClient {
//   // Use http:// NOT https:// for local IPs
//   final String baseUrl = 'https://sheqlee-platform.onrender.com/api/v1';

//   Future<Map<String, dynamic>> get(String path) async {
//     try {
//       final response = await http
//           .get(
//             Uri.parse('$baseUrl$path'),
//             headers: {'Content-Type': 'application/json'},
//           )
//           .timeout(const Duration(seconds: 50)); // Stops the "Freeze" after 5s

//       return _processResponse(response);
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // ADD THIS PATCH METHOD
//   Future<Map<String, dynamic>> patch(String path, dynamic data) async {
//     try {
//       final response = await http
//           .patch(
//             Uri.parse('$baseUrl$path'),
//             headers: {
//               'Content-Type': 'application/json',
//               'Accept': 'application/json',
//               // Note: Ensure you add your Auth Token here if your backend requires it
//             },
//             body: jsonEncode(data),
//           )
//           .timeout(const Duration(seconds: 5));

//       return _processResponse(response);
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   Future<Map<String, dynamic>> post(
//     String path,
//     Map<String, dynamic> body,
//   ) async {
//     try {
//       final response = await http
//           .post(
//             Uri.parse('$baseUrl$path'),
//             headers: {'Content-Type': 'application/json'},
//             body: jsonEncode(body),
//           )
//           .timeout(const Duration(seconds: 5));

//       return _processResponse(response);
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   Map<String, dynamic> _processResponse(http.Response response) {
//     final decoded = jsonDecode(response.body);
//     if (response.statusCode >= 200 && response.statusCode < 300) {
//       return {'success': true, 'data': decoded};
//     }
//     return {'success': false, 'message': decoded['message'] ?? 'Error'};
//   }

//   Map<String, dynamic> _handleError(dynamic e) {
//     // This prevents the app from pausing/freezing
//     print("Network log: $e");
//     return {'success': false, 'message': 'Connection failed'};
//   }
// }

// final httpClientProvider = Provider((ref) => AppNetworkClient());
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shqlee_free/features/auth/providers/user_provider.dart'; // Ensure this path is correct

class AppNetworkClient {
  final Ref ref; // Add Ref to access other providers
  final String baseUrl = 'https://sheqlee-platform.onrender.com/api/v1';

  AppNetworkClient(this.ref);

  // Helper to get headers with Token
  // Inside network_provider.dart -> _getHeaders method

  Future<Map<String, String>> _getHeaders() async {
    final userAsync = ref.read(userProvider);
    String? token;

    if (userAsync.hasValue && userAsync.value != null) {
      try {
        // We use dynamic access to check for the token property
        token = (userAsync.value as dynamic).token;
      } catch (e) {
        print('❌ DEBUG: Could not extract token from UserModel: $e');
      }
    }

    // PRINTING DEBUG INFO
    print('-------------------------------------------');
    print('🟡 NETWORK DEBUG: Request Headers');
    print(
      '   Token Found: ${token != null ? "YES (Starts with: ${token.substring(0, 10)}...)" : "NO (NULL)"}',
    );

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    if (token == null) {
      print('⚠️ WARNING: Sending request WITHOUT Authorization header!');
    }
    print('-------------------------------------------');

    return headers;
  }

  Future<Map<String, dynamic>> get(String path) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .get(Uri.parse('$baseUrl$path'), headers: headers)
          .timeout(const Duration(seconds: 50));

      return _processResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Map<String, dynamic>> patch(String path, dynamic data) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .patch(
            Uri.parse('$baseUrl$path'),
            headers: headers,
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 5));

      return _processResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .post(
            Uri.parse('$baseUrl$path'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 5));

      return _processResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Map<String, dynamic> _processResponse(http.Response response) {
    // PRINTING SERVER RESPONSE STATUS
    print(
      '🔵 SERVER RESPONSE: [${response.statusCode}] ${response.request?.url}',
    );

    try {
      final decoded = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {'success': true, 'data': decoded};
      }

      // If it fails, print the exact error message from the backend
      print('🔴 BACKEND ERROR: ${decoded['message']}');
      return {'success': false, 'message': decoded['message'] ?? 'Error'};
    } catch (e) {
      print('🔴 JSON DECODE ERROR: $e');
      print('   Raw Body: ${response.body}');
      return {'success': false, 'message': 'Invalid server response'};
    }
  }

  Map<String, dynamic> _handleError(dynamic e) {
    print("Network log error: $e");
    return {'success': false, 'message': 'Connection failed'};
  }
}

// Update the provider to pass 'ref'
final httpClientProvider = Provider((ref) => AppNetworkClient(ref));
