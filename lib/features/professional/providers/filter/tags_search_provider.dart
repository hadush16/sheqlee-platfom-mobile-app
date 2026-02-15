import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/data/models/job.dart';

import 'package:shqlee_free/data/services/job_api.dart';
import 'package:shqlee_free/features/professional/providers/filter/filter_provider.dart';

final tagFilteredJobsProvider = FutureProvider.autoDispose<List<Job>>((
  ref,
) async {
  final searchState = ref.watch(filterSearchProvider);

  // If no tag is selected, we don't need to fetch anything
  if (searchState.activeTagId == null) return [];

  // 1. Get the instance of the API
  final api = ref.watch(jobApiProvider);

  // 2. Use fetchJobs (the existing method in your JobApi)
  // We pass '1' as the initial page
  return await api.fetchJobs(
    1,
    tagId: searchState.activeTagId,
    query: searchState.searchQuery,
  );
});
