import 'package:shqlee_free/data/models/tag_model.dart';

extension JobStringExtension on String {
  String toDisplayTitle() {
    if (isEmpty) return this;
    return replaceAll('_', ' ')
        .split(' ')
        .map(
          (str) =>
              str.isNotEmpty ? str[0].toUpperCase() + str.substring(1) : str,
        )
        .join(' ');
  }
}

class Job {
  final String id;
  final String title;
  final String companyName;
  final String shortDescription;
  final String description;
  final String location;
  final String employmentType;
  final String experienceLevel;
  final String categoryId;
  final List<Tag> tagIds;
  final List<String>? tags; // The list of slugs/strings
  final Map<String, dynamic> salary;
  final DateTime createdAt;

  Job({
    required this.id,
    required this.title,
    required this.companyName,
    required this.shortDescription,
    required this.description,
    required this.location,
    required this.employmentType,
    required this.experienceLevel,
    required this.categoryId,
    required this.tagIds,
    this.tags,
    required this.salary,
    required this.createdAt,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    // 1. Handle Tags (check if they are Objects or Strings)
    var rawTags = json['tags'] as List? ?? [];

    List<Tag> parsedTagObjects = [];
    List<String> parsedTagSlugs = [];

    for (var t in rawTags) {
      if (t is Map<String, dynamic>) {
        parsedTagObjects.add(Tag.fromJson(t));
        // If it's an object, grab the name or slug for the string list
        parsedTagSlugs.add(t['name']?.toString().toLowerCase() ?? "");
      } else {
        parsedTagSlugs.add(t.toString().toLowerCase());
      }
    }
    // 2. Handle Company (Postman shows it as a String ID)
    String companyDisplay = "Unknown Company";
    if (json["company"] is Map) {
      companyDisplay = json["company"]["name"] ?? "Unknown Company";
    } else if (json["company"] is String) {
      // If it's just an ID, you might want to show "Hiring Company" or similar
      companyDisplay = "Company ID: ${json["company"]}";
    }

    // 3. Handle Category (Ensures we get the ID regardless of population)
    String catId = "";
    if (json["category"] is Map) {
      catId = json["category"]["_id"] ?? "";
    } else {
      catId = json["category"]?.toString() ?? "";
    }

    // 2. Handle Descriptions (ensure they are different)
    String fullDesc = json["description"] ?? "";
    // If backend doesn't provide 'summary', we fallback to a substring
    String shortDesc =
        json["summary"] ??
        (fullDesc.length > 100 ? "${fullDesc.substring(0, 100)}..." : fullDesc);

    // 3. Final Return (Ensures no 'null' is returned)
    return Job(
      id: json["_id"] ?? json["id"] ?? "",
      title: json["title"] ?? "Untitled Job",
      companyName: companyDisplay,
      shortDescription: shortDesc,
      description: fullDesc,
      location: json["location"] ?? "Remote",
      employmentType: json['employmentType'] ?? 'full_time',
      experienceLevel: json["experienceLevel"] ?? "intermediate",
      categoryId: catId,
      tagIds: parsedTagObjects,
      tags: parsedTagSlugs,
      salary: Map<String, dynamic>.from(
        json["salary"] ??
            {"min": 0, "max": 0, "currency": "ETB", "unit": "month"},
      ),
      createdAt: DateTime.tryParse(json["createdAt"] ?? "") ?? DateTime.now(),
      // id: json["_id"] ?? "",
      // title: json["title"] ?? "",
      // companyName: (json["company"] is Map)
      //     ? json["company"]["name"]
      //     : "Unknown Company",
      // shortDescription: shortDesc,
      // description: fullDesc,
      // location: json["location"] ?? "Remote",
      // employmentType: json['employmentType'] ?? 'full_time',
      // experienceLevel: json["experienceLevel"] ?? "Junior",
      // // ✅ FIX: Handle populated category object
      // categoryId: (json["category"] is Map)
      //     ? (json["category"]["_id"] ?? "")
      //     : (json["category"] ?? ""),
      // tagIds: parsedTagObjects,
      // tags: parsedTagSlugs, // Now this contains lowercase strings for searching
      // salary:
      //     json["salary"] ??
      //     {"min": 0, "max": 0, "currency": "ETB", "unit": "month"},
      // createdAt: DateTime.parse(
      //   json["createdAt"] ?? DateTime.now().toIso8601String(),
      // ),
    );
  }
}
