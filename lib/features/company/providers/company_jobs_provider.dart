import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/data/models/job.dart';
import 'package:shqlee_free/data/services/job_api.dart';

// We use .family so you can pass the companyId from the UI
final companyJobsProvider =
    AsyncNotifierProviderFamily<CompanyJobsNotifier, List<Job>, String>(
      CompanyJobsNotifier.new,
    );

class CompanyJobsNotifier extends FamilyAsyncNotifier<List<Job>, String> {
  int _page = 1;
  bool _isFetchingMore = false;
  // 1. Define the boolean flag

  // 2. Define the getter that the UI is looking for
  bool get isFetchingMore => _isFetchingMore;

  // ✅ Use the same API instance as the Professional side
  JobApi get _api => ref.read(jobApiProvider);

  @override
  Future<List<Job>> build(String arg) async {
    _page = 1;
    return await _fetchJobs(1);
  }

  Future<List<Job>> _fetchJobs(int page) async {
    // We use the same fetchJobs method that works for the Professional
    // This ensures the JSON parsing (data -> data -> jobs) is identical
    return await _api.fetchJobs(page);
  }

  Future<void> refreshJobs() async {
    state = const AsyncLoading();
    try {
      final latestJobs = await _fetchJobs(1);
      _page = 1;
      state = AsyncData(latestJobs);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }

  Future<void> fetchMoreJobs() async {
    if (_isFetchingMore || state.isLoading) return;
    _isFetchingMore = true;

    try {
      final nextPage = _page + 1;
      final olderJobs = await _fetchJobs(nextPage);

      if (olderJobs.isNotEmpty) {
        final currentJobs = state.value ?? [];
        _page = nextPage;
        state = AsyncData([...currentJobs, ...olderJobs]);
      }
    } catch (e) {
      debugPrint("Pagination Error: $e");
    } finally {
      _isFetchingMore = false;
    }
  }
}
