import 'package:shqlee_free/data/models/category_model.dart';
import 'package:shqlee_free/data/models/job.dart';

class CategoryJobResponse {
  final List<Job> jobs;
  final int total;
  final Category? category; // Add this line

  CategoryJobResponse({
    required this.jobs,
    required this.total,
    this.category, // Add this
  });

  factory CategoryJobResponse.fromJson(Map<String, dynamic> json) {
    return CategoryJobResponse(
      jobs: (json['data']['jobs'] as List).map((j) => Job.fromJson(j)).toList(),
      total: json['results'] ?? 0,
      // Map the category object if your API provides it in the same response
      category: json['data']['category'] != null
          ? Category.fromJson(json['data']['category'])
          : null,
    );
  }
}
