import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/core/network/network_provider.dart'; // Adjust path
import 'package:shqlee_free/data/models/job.dart'; // Adjust path

import 'package:shqlee_free/features/company/providers/my_company/my_compay_provider.dart';

final dashboardJobsProvider = FutureProvider<List<Job>>((ref) async {
  final company = await ref.watch(myCompanyProvider.future);
  if (company == null) return [];

  final client = ref.read(httpClientProvider);

  final result = await client.get('/companies/jobs/${company.id}/my');

  print('🟢 RAW JOBS RESPONSE:');
  print(result);

  if (result['success'] != true) {
    throw result['message'] ?? 'Failed to load jobs';
  }

  final backend = result['data'];

  if (backend['status'] != 'success') {
    throw backend['message'] ?? 'Backend error';
  }

  final List jobsList = backend['data']['jobs'] ?? [];

  print('✅ JOBS COUNT: ${jobsList.length}');

  return jobsList.map((e) => Job.fromJson(e)).toList();
});
