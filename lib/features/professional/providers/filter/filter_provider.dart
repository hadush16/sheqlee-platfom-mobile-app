import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/data/models/category_model.dart';
import 'package:shqlee_free/data/models/filter_model.dart';
import 'package:shqlee_free/data/services/job_api.dart';

// IMPORTANT: Import the file where your mockTags and mockCategories are located
// import 'package:sheqlee/data/mock_data.dart';

// --- SEARCH STATE LOGIC ---

class FilterSearchState {
  final String searchQuery;
  final String? activeCategoryId; // Define this
  final String? activeTagId;

  FilterSearchState({
    this.searchQuery = "",
    this.activeCategoryId,
    this.activeTagId,
  });

  FilterSearchState copyWith({
    String? searchQuery,
    String? activeCategoryId,
    String? activeTagId,
  }) {
    return FilterSearchState(
      searchQuery: searchQuery ?? this.searchQuery,
      activeCategoryId: activeCategoryId ?? this.activeCategoryId,
      activeTagId: activeTagId ?? this.activeTagId,
    );
  }
}

class FilterSearchNotifier extends Notifier<FilterSearchState> {
  @override
  FilterSearchState build() => FilterSearchState();

  // void setSearchTag(String tagId) {
  //   state = state.copyWith(activeTagId: tagId, activeCategoryId: null);
  // }
  // FIX: When setting a Tag, clear the Category and Search Query
  void setSearchTag(String tagId) {
    // Reset everything else when searching by a specific Tag ID
    state = FilterSearchState(activeTagId: tagId);
  }

  void setSearchCategory(String categoryId) {
    // Clear the search query and tag when a category is selected from the dropdown
    state = state.copyWith(activeCategoryId: categoryId, activeTagId: null);
  }

  void updateQuery(String query) {
    // Clear category and tag when the user types a manual search
    state = FilterSearchState(searchQuery: query);
  }

  void clearFilters() {
    state = FilterSearchState();
  }
}

final filterSearchProvider =
    NotifierProvider<FilterSearchNotifier, FilterSearchState>(
      FilterSearchNotifier.new,
    );

// 1. Fixed FilterData Provider
final filterDataProvider = FutureProvider<FilterData>((ref) async {
  // ✅ Get the instance of JobApi using the provider
  final api = ref.watch(jobApiProvider);

  // ✅ Call methods on the instance 'api', not the Class 'JobApi'
  final categories = await api.fetchCategories();
  final tags = await api.fetchTags();

  return FilterData(categories: categories, tags: tags);
});

// 2. Fixed Job Categories Provider
final jobCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  // ✅ Get the instance of JobApi
  final api = ref.watch(jobApiProvider);

  return await api.fetchCategories();
});
