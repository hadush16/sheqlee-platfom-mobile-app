// lib/providers/category_jobs_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/core/network/network_provider.dart';
import 'package:shqlee_free/data/models/category_job_response.dart';
import 'package:shqlee_free/data/services/category_details_api.dart';
// Import your dioProvider location

final categoryDetailsApiProvider = Provider((ref) {
  final client = ref.watch(httpClientProvider);
  return CategoryDetailsApi(client);
});

final categorytotalJobsProvider =
    FutureProvider.family<CategoryJobResponse, String>((ref, slug) async {
      final api = ref.read(categoryDetailsApiProvider);
      return await api.getJobsByCategory(slug);
    });

final categorySubscriptionProvider =
    StateNotifierProvider<CategorySubscriptionNotifier, Set<String>>((ref) {
      return CategorySubscriptionNotifier();
    });

class CategorySubscriptionNotifier extends StateNotifier<Set<String>> {
  CategorySubscriptionNotifier() : super({});

  // Named 'toggle' to fix your undefined_method error
  void toggle(String id) {
    if (state.contains(id)) {
      state = {...state}..remove(id);
    } else {
      state = {...state}..add(id);
    }
  }
}
