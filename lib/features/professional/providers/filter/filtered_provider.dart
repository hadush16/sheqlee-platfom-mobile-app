import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/data/models/job.dart';
import 'package:shqlee_free/data/services/job_api.dart';
import 'package:shqlee_free/features/professional/providers/filter/filter_provider.dart';
import 'package:shqlee_free/features/professional/providers/filter/job_filter_logic_provider.dart';

class FilteredJobsNotifier extends AsyncNotifier<List<Job>> {
  int _page = 1;
  bool _isFetchingMore = false;
  bool _hasReachedMax = false;

  // ✅ Helper to get the API instance
  JobApi get _api => ref.read(jobApiProvider);

  @override
  Future<List<Job>> build() async {
    final searchState = ref.watch(filterSearchProvider);
    final criteria = ref.watch(jobFilterCriteriaProvider);

    _page = 1;
    _hasReachedMax = false;

    // ✅ Use _api instead of JobApi
    return await _api.fetchJobs(
      _page,
      query: searchState.searchQuery,
      categoryId: criteria.categoryId ?? searchState.activeCategoryId,
      typeId: criteria.typeId,
      levelId: criteria.levelId,
      tagId: searchState.activeTagId,
    );
  }

  Future<void> fetchMore() async {
    if (_isFetchingMore || _hasReachedMax || state.isLoading) return;

    final searchState = ref.read(filterSearchProvider);
    final criteria = ref.read(jobFilterCriteriaProvider);

    _isFetchingMore = true;
    try {
      final nextPage = _page + 1;

      // ✅ Use _api instead of JobApi
      final newJobs = await _api.fetchJobs(
        nextPage,
        query: searchState.searchQuery,
        categoryId: criteria.categoryId ?? searchState.activeCategoryId,
        typeId: criteria.typeId,
        levelId: criteria.levelId,
        tagId: searchState.activeTagId,
      );

      if (newJobs.isEmpty) {
        _hasReachedMax = true;
      } else {
        _page = nextPage;
        final currentJobs = state.value ?? [];
        state = AsyncData([...currentJobs, ...newJobs]);
      }
    } catch (e, st) {
      state = AsyncError(e, st);
    } finally {
      _isFetchingMore = false;
      ref.notifyListeners();
    }
  }
}

final filteredJobsProvider =
    AsyncNotifierProvider<FilteredJobsNotifier, List<Job>>(
      FilteredJobsNotifier.new,
    );
