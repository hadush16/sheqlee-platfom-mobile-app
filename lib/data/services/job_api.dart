import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/core/network/network_provider.dart';
import 'package:shqlee_free/data/models/category_model.dart';
import 'package:shqlee_free/data/models/job.dart';
import 'package:shqlee_free/data/models/tag_model.dart';

final jobApiProvider = Provider((ref) {
  // We get the custom http client we built earlier
  final client = ref.watch(httpClientProvider);
  return JobApi(client);
});

class JobApi {
  final AppNetworkClient _client; // Changed from Dio to your custom client
  JobApi(this._client);

  static const String jobsPath = "/jobs";
  static const String categoriesPath = "/categories";
  static const String tagsPath = "/tags";
  Future<List<Job>> fetchJobs(
    int page, {
    String? query,
    String? categoryId,
    String? typeId, // ADD THIS
    String? levelId,
    String? tagId,
  }) async {
    // Use 'search' to match your Node.js exports.getAllPublishedJobs
    String queryString = "?page=$page&limit=10";
    if (query != null && query.isNotEmpty) queryString += "&search=$query";
    if (categoryId != null && categoryId.isNotEmpty) {
      queryString += "&category=$categoryId";
    }
    if (typeId != null && typeId.isNotEmpty) queryString += "&type=$typeId";
    if (levelId != null && levelId.isNotEmpty) queryString += "&level=$levelId";
    if (tagId != null && tagId.isNotEmpty) queryString += "&tag=$tagId";

    final result = await _client.get('$jobsPath$queryString');

    // Your backend returns { "status": "success", ... }
    if (result['success'] == true || result['status'] == 'success') {
      // 1. result['data'] is the full JSON from your Render link
      final rawData = result['data'];

      // 2. We must go: rawData -> 'data' -> 'jobs'
      if (rawData != null && rawData['data'] != null) {
        final List? jobsList = rawData['data']['jobs'];

        if (jobsList != null) {
          return jobsList.map((json) => Job.fromJson(json)).toList();
        }
      }
    }
    return [];
  }

  Future<List<Category>> fetchCategories() async {
    final result = await _client.get(categoriesPath);
    if (result['success'] == true) {
      final data = result['data'];
      if (data['data'] != null && data['data']['categories'] != null) {
        final List rawList = data['data']['categories'];
        return rawList.map((json) => Category.fromJson(json)).toList();
      }
    }
    return [];
  }

  Future<List<Tag>> fetchTags() async {
    final result = await _client.get(tagsPath);
    if (result['success'] == true) {
      final data = result['data']['data'];
      final List rawList = (data is Map) ? data['tags'] : data;
      return rawList.map((json) => Tag.fromJson(json)).toList();
    }
    return [];
  }
}
