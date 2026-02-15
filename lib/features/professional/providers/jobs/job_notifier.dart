import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/data/models/job.dart';
import 'package:shqlee_free/data/services/job_api.dart';

class JobsNotifier extends AsyncNotifier<List<Job>> {
  int _page = 1;
  bool _isFetchingMore = false;
  bool get isFetchingMore => _isFetchingMore;

  // ✅ Correct way: Access the API through the ref property of the Notifier
  // This links your Notifier to the JobApi which uses the Base Network
  JobApi get _api => ref.read(jobApiProvider);

  @override
  Future<List<Job>> build() async {
    _page = 1;
    // We use a try-catch here to ensure the UI doesn't hang
    // if the network is unreachable
    try {
      return await _api.fetchJobs(_page);
    } catch (e, stack) {
      // This forces the UI out of "Loading" and into "Error"
      state = AsyncError(e, stack);
      return [];
    }
  }

  Future<void> refreshJobs() async {
    try {
      final latestJobs = await _api.fetchJobs(1);
      _page = 1;
      state = AsyncData(latestJobs);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }

  Future<void> fetchMoreJobs() async {
    if (_isFetchingMore || state.isLoading) return;

    _isFetchingMore = true;
    ref.notifyListeners();

    try {
      final nextPage = _page + 1;
      final olderJobs = await _api.fetchJobs(nextPage);

      if (olderJobs.isNotEmpty) {
        final currentJobs = state.value ?? [];
        final existingIds = currentJobs.map((j) => j.id).toSet();
        final filteredOlder = olderJobs
            .where((j) => !existingIds.contains(j.id))
            .toList();

        _page = nextPage;
        state = AsyncData([...currentJobs, ...filteredOlder]);
      }
    } catch (e) {
      debugPrint("Pagination Error: $e");
    } finally {
      _isFetchingMore = false;
      ref.notifyListeners();
    }
  }
}

// Keep your provider declaration as is
final jobsProvider = AsyncNotifierProvider<JobsNotifier, List<Job>>(
  JobsNotifier.new,
);
