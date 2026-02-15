// 1. Dynamic Provider for Employment Types
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/data/models/job.dart';
import 'package:shqlee_free/data/models/job_level_model.dart';
import 'package:shqlee_free/data/models/job_type_model.dart';
import 'package:shqlee_free/features/professional/providers/jobs/job_notifier.dart';

int _getInternalLevelValue(String levelId) {
  final l = levelId.toLowerCase();
  if (l.contains('begin') || l.contains('junior')) return 1;
  if (l.contains('inter')) return 2;
  if (l.contains('seni')) return 3;
  if (l.contains('expert')) return 4;
  return 0; // Default for anything else
}

// 2. Your dynamic provider
final dynamicJobLevelsProvider = Provider<List<JobLevel>>((ref) {
  final jobsAsync = ref.watch(jobsProvider);

  return jobsAsync.maybeWhen(
    data: (jobs) {
      // Use .toSet() on the IDs/Strings to kill duplicates instantly
      final uniqueLevelStrings = jobs
          .map((j) => j.experienceLevel.trim())
          .whereType<String>()
          .toSet()
          .toList();

      final List<JobLevel> levelObjects = uniqueLevelStrings.map((name) {
        return JobLevel(
          id: name,
          name: name.toDisplayTitle(),
          levelValue: _getInternalLevelValue(name), // This call will now work
        );
      }).toList();

      // 3. Sort them so 1 is at the top, 4 is at the bottom
      levelObjects.sort((a, b) => a.levelValue.compareTo(b.levelValue));

      return levelObjects;
    },
    orElse: () => [],
  );
});

final dynamicJobTypesProvider = Provider<List<JobType>>((ref) {
  final jobsAsync = ref.watch(jobsProvider);

  return jobsAsync.maybeWhen(
    data: (jobs) {
      // 1. Extract and Normalize (Clean the data)
      final uniqueTypeStrings = jobs
          .map((j) => j.employmentType.trim()) // Remove hidden spaces
          .where((type) => type.isNotEmpty) // Ensure no empty strings
          .map((type) => type.toLowerCase()) // Make lowercase for comparison
          .toSet() // Remove duplicates
          .toList();

      // 2. Map back to JobType objects
      return uniqueTypeStrings
          .map(
            (type) => JobType(
              id: type,
              name: type.toDisplayTitle(), // 'full_time' becomes 'Full Time'
            ),
          )
          .toList();
    },
    orElse: () => [],
  );
});
