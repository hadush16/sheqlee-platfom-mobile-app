import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/data/models/tag_model.dart';
import 'package:shqlee_free/features/professional/providers/tags/tags_provider_for_details%20screen.dart';
import 'package:shqlee_free/features/shared/widgets/companies/company_widgets.dart';
import 'package:shqlee_free/features/shared/widgets/general_reusable/resizesable_sliver_appbar.dart';
import 'package:shqlee_free/features/shared/widgets/general_reusable/tags_related%20_category_list.dart';
import 'package:shqlee_free/features/shared/widgets/home/job_card.dart';
import 'package:shqlee_free/features/shared/widgets/subscription/subscription.dart';

class TagDetailScreen extends ConsumerWidget {
  final Tag tag;

  const TagDetailScreen({super.key, required this.tag});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(tagStatsProvider(tag.id));
    final jobsAsync = ref.watch(jobsByTagProvider(tag.id));

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // HEADER: Reusing your DynamicSliverHeader
          SliverPersistentHeader(
            pinned: true,
            delegate: DynamicSliverHeader(
              title: "Details",
              showSearch: false,
              metadata: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        tag.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      AppSubscribeBell(id: tag.id, type: 'tag', size: 24),
                    ],
                  ),
                  Row(
                    children: [
                      const CompanyMetaTag(label: "89 Jobs"),
                      const SizedBox(width: 8),
                      const CompanyMetaTag(label: "1780 Subs"),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NAME & BELL
                  Row(
                    children: [
                      Text(
                        tag.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      AppSubscribeBell(id: tag.id, type: 'tag', size: 24),
                    ],
                  ),
                  const SizedBox(height: 15),

                  // STATS: Reusing CompanyMetaTag with fallback logic
                  statsAsync.when(
                    data: (stats) => Row(
                      children: [
                        CompanyMetaTag(label: stats['jobs']!), //
                        const SizedBox(width: 8),
                        CompanyMetaTag(label: stats['subs']!), //
                      ],
                    ),
                    loading: () => const CircularProgressIndicator(),
                    error: (_, __) => Row(
                      children: [
                        const CompanyMetaTag(label: "89 Jobs"),
                        const SizedBox(width: 8),
                        const CompanyMetaTag(label: "1780 Subs"),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),

                  // DESCRIPTION
                  const SizedBox(height: 8),
                  Text(
                    tag.description,
                    style: TextStyle(
                      color: Colors.grey[600],
                      height: 1.5,
                      fontSize: 14,
                    ),
                  ),
                  TagRelatedCategoryList(tag: tag),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),

          // JOBS LIST: Reusing JobCard
          jobsAsync.when(
            data: (jobs) {
              if (jobs.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(child: Text("No current openings.")),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: JobCard(job: jobs[index]), //
                    ),
                    childCount: jobs.length,
                  ),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => SliverToBoxAdapter(
              child: Center(child: Text("Error syncing jobs")),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }
}
