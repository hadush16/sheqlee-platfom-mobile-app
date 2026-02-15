import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/data/models/job.dart';

class JobMetadataSection extends ConsumerWidget {
  final Job job;
  final bool showRocketIcon;

  const JobMetadataSection({
    super.key,
    required this.job,
    this.showRocketIcon = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Helper to format 'full_time' -> 'Full Time'
    String formatBackendString(String text) {
      if (text.isEmpty) return "";
      return text
          .replaceAll('_', ' ')
          .split(' ')
          .map((word) {
            if (word.isEmpty) return "";
            return word[0].toUpperCase() + word.substring(1);
          })
          .join(' ');
    }

    final String typeName = formatBackendString(job.employmentType);
    final String levelName = formatBackendString(job.experienceLevel);

    // 2. Format Salary Text from the Map
    String salaryText = "";
    final s = job.salary;
    if (s['min'] != null && s['max'] != null && s['min'] != 0) {
      salaryText = "${s['min']} - ${s['max']} ${s['currency']}";
    } else if (s['currency'] != null && s['currency'].toString().isNotEmpty) {
      salaryText = "${s['currency']}";
    } else {
      salaryText = "Negotiable";
    }

    // 3. Create the list of strings to display
    final List<String> metadata = [
      if (typeName.isNotEmpty) typeName,
      if (levelName.isNotEmpty) levelName else "No Level",
      if (salaryText.isNotEmpty) salaryText,
    ];
    // 4. Return the Wrap with actual children mapping
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (showRocketIcon) _buildIconlevel(),
        // This was missing/commented out in your code:
        ...metadata.map((text) => _buildTextChip(text)),
      ],
    );
  }

  Widget _buildIconlevel() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: const BoxDecoration(
        color: Colors.black,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.rocket_launch, color: Colors.white, size: 14),
    );
  }

  Widget _buildTextChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          color: Colors.black87,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
