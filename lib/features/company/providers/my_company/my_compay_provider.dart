import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/core/network/network_provider.dart';
import 'package:shqlee_free/data/models/company_model.dart';

final myCompanyProvider = FutureProvider<CompanyModel?>((ref) async {
  final client = ref.read(httpClientProvider);

  try {
    final result = await client.get('/companies/my-company');

    if (result['success'] != true) {
      print('❌ Backend Error: ${result['message']}');
      return null;
    }

    final responseBody = result['data'];

    // 1. Check if 'data' exists
    if (responseBody['data'] == null) {
      print('⚠️ JSON Structure mismatch: "data" is null');
      return null;
    }

    // 2. Access the company object directly (It's a Map, not a List)
    final companyData = responseBody['data']['company'];

    if (companyData == null) {
      print('⚠️ No company data found in response');
      return null;
    }

    // 3. Convert to Model and Print Name
    final company = CompanyModel.fromJson(companyData);

    // 🔥 THIS IS WHAT YOU ASKED FOR:
    print('✅ SUCCESS: Found Company Name -> ${company.name}');

    return company;
  } catch (e) {
    print('--- CLIENT SIDE ERROR ---');
    print('Error Type: ${e.runtimeType}');
    print('Message: $e');
    return null;
  }
});
