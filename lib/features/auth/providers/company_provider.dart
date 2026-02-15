// // lib/providers/company_provider.dart
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:shqlee_free/core/network/network_provider.dart';
// import 'package:shqlee_free/features/auth/providers/user_provider.dart';

// final myCompanyProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
//   // Watch the user; if they aren't an employer, don't even call the API
//   final user = ref.watch(userProvider).value;

//   if (user == null || user.accountType != 'employer') {
//     return null;
//   }

//   final client = ref.read(httpClientProvider);
//   try {
//     // Separate API call to get employer's company
//     final result = await client.get('/companies/my-company');

//     if (result['status'] == 'success' || result['success'] == true) {
//       return result['data'] as Map<String, dynamic>;
//     }
//   } catch (e) {
//     print("Dedicated Company Provider Error: $e");
//   }
//   return null;
// });
