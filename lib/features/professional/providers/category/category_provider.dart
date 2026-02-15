import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/data/models/category_model.dart';
import 'package:shqlee_free/features/professional/providers/filter/filter_provider.dart';
//import 'package:sheqlee/data/mock_data.dart';

// // Provider to get a specific category's job count
final categoryJobsProvider = Provider.family<int, String>((ref, categoryId) {
  final categoriesAsync = ref.watch(jobCategoriesProvider);
  return categoriesAsync.maybeWhen(
    data: (categories) => categories
        .firstWhere(
          (c) => c.id == categoryId,
          // FIX: Add required named parameters here
          orElse: () => Category(
            id: '',
            name: '',
            slug: '',
            description: '',
            totalJobs: 0,
            totalSubscribers: 0,
          ),
        )
        .totalJobs, // Updated from jobsCount to totalJobs to match your model
    orElse: () => 0,
  );
});

// Provider to get a specific category's subscriber count
final categorySubsProvider = Provider.family<int, String>((ref, categoryId) {
  final categoriesAsync = ref.watch(jobCategoriesProvider);
  return categoriesAsync.maybeWhen(
    data: (categories) => categories
        .firstWhere(
          (c) => c.id == categoryId,
          // FIX: Add required named parameters here
          orElse: () => Category(
            id: '',
            name: '',
            slug: '',
            description: '',
            totalJobs: 0,
            totalSubscribers: 0,
          ),
        )
        .totalSubscribers, // Updated from subsCount to totalSubscribers
    orElse: () => 0,
  );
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
