import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/core/network/network_provider.dart';
import 'package:shqlee_free/data/models/category_model.dart';
import 'package:shqlee_free/data/models/job.dart';
import 'package:shqlee_free/data/services/job_api.dart';

// ADD THIS: Provide the instance of JobApi
final jobApiProvider = Provider<JobApi>(
  (ref) => JobApi(ref.watch(httpClientProvider)),
);

// UPDATE: jobsByCategoryProvider
final jobsByCategoryProvider = FutureProvider.family<List<Job>, Category>((
  ref,
  category,
) async {
  try {
    // Change JobApi.fetchJobs() to:
    final api = ref.watch(jobApiProvider);
    return await api.fetchJobs(1, categoryId: category.slug);
  } catch (e) {
    debugPrint("Error: $e");
    return [];
  }
});

// UPDATE: jobCategoriesProvider
final jobCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  // Change JobApi.fetchCategories() to:
  final api = ref.watch(jobApiProvider);
  await Future.delayed(const Duration(milliseconds: 200));
  return await api.fetchCategories();
});
