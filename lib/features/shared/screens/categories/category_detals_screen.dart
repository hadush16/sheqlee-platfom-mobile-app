// screens/categories/category_details_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shqlee_free/data/models/category_model.dart';
import 'package:shqlee_free/features/auth/providers/user_provider.dart';
import 'package:shqlee_free/features/professional/providers/category/category_jobs_provider.dart';
import 'package:shqlee_free/features/shared/widgets/general_reusable/resizesable_sliver_appbar.dart';
import 'package:shqlee_free/features/shared/widgets/home/job_card.dart';

// local state for the bell icon
final isSubscribedProvider = StateProvider.family<bool, String>(
  (ref, categoryId) => false,
);

class CategoryDetailsScreen extends ConsumerWidget {
  final Category category;

  const CategoryDetailsScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);
    final user = userAsync.value;
    final categoryDataAsync = ref.watch(
      categorytotalJobsProvider(category.slug),
    );
    final isSubscribed = ref.watch(isSubscribedProvider(category.id));

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        // 'primary: true' lets the Scrollbar find this scroll view automatically
        primary: true,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          /// 🔙 Reusable Dynamic Header
          SliverPersistentHeader(
            pinned: true,
            delegate: DynamicSliverHeader(
              title: 'Details',
              showSearch: false,
              metadata: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          category.name,
                          style: const TextStyle(
                            fontSize: 16, // Slightly larger for detail view
                            fontWeight: FontWeight.bold,
                            fontFamily: 'pretendard',
                            color: Color(0xff333333),
                          ),
                        ),
                      ),
                      if (user?.accountType != 'employer')
                        GestureDetector(
                          onTap: () =>
                              ref
                                      .read(
                                        isSubscribedProvider(
                                          category.id,
                                        ).notifier,
                                      )
                                      .state =
                                  !isSubscribed,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 15.0),
                            child: SvgPicture.asset(
                              isSubscribed
                                  ? 'assets/icons/bell-ring-solid.svg'
                                  : 'assets/icons/bell-ring-outline.svg',
                              width: 17,
                              colorFilter: ColorFilter.mode(
                                isSubscribed
                                    ? const Color(0xffa06cd5)
                                    : Color(0xffa06cd5),
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  categoryDataAsync.when(
                    data: (result) => Row(
                      children: [
                        _buildPill("${result.total} Jobs"),
                        const SizedBox(width: 10),
                        _buildPill("${category.totalSubscribers} Subs"),
                      ],
                    ),
                    loading: () => const SizedBox(height: 0),

                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),

          /// 📄 Main Content (Metadata and Description)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 🔹 Header with local state Bell Icon
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          category.name,
                          style: const TextStyle(
                            fontSize: 22, // Slightly larger for detail view
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (user?.accountType != 'employer')
                        GestureDetector(
                          onTap: () =>
                              ref
                                      .read(
                                        isSubscribedProvider(
                                          category.id,
                                        ).notifier,
                                      )
                                      .state =
                                  !isSubscribed,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 15.0),
                            child: SvgPicture.asset(
                              isSubscribed
                                  ? 'assets/icons/bell-ring-solid.svg'
                                  : 'assets/icons/bell-ring-outline.svg',
                              width: 23,
                              colorFilter: ColorFilter.mode(
                                isSubscribed
                                    ? const Color(0xffa06cd5)
                                    : Color(0xffa06cd5),
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 10),

                  /// 🔹 Meta Data
                  categoryDataAsync.when(
                    data: (result) => Row(
                      children: [
                        _buildPill("${result.total} Jobs"),
                        const SizedBox(width: 10),
                        _buildPill("${category.totalSubscribers} Subs"),
                      ],
                    ),
                    loading: () => const SizedBox(height: 20),

                    error: (_, __) => const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 12),
                  Text(
                    category.description.isNotEmpty
                        ? category.description
                        : "No description available for this category.", // Placeholder if empty
                    maxLines:
                        2, // Limits length so the card doesn't get too tall
                    overflow:
                        TextOverflow.ellipsis, // Adds "..." if text is too long
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xff666666),
                      height: 1.4, // Adds a little line spacing for readability
                    ),
                  ),

                  /// 🔹 Tags Section
                  const SizedBox(height: 8),

                  // Check if tags exist and are not empty
                  (category.tags != null && category.tags!.isNotEmpty)
                      ? Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: category.tags!
                              .map((tag) => _buildTag(tag.toString()))
                              .toList(),
                        )
                      : const Text(
                          "No tags ",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),

                  const Divider(height: 30),
                ],
              ),
            ),
          ),

          /// 🔹 Job Cards List
          categoryDataAsync.when(
            loading: () => const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(color: Color(0xffa06cd5)),
              ),
            ),
            error: (err, _) => SliverToBoxAdapter(
              child: Center(child: Text('Error loading jobs: $err')),
            ),
            data: (result) {
              if (result.jobs.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(child: Text("No jobs found.")),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: JobCard(job: result.jobs[index]),
                    ),
                    childCount: result.jobs.length,
                  ),
                ),
              );
            },
          ),

          // Bottom Padding
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  // Consistent Pill design
  Widget _buildPill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xfff8f9fa),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color.fromARGB(255, 0, 0, 0)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xfff3f0ff), // Very light purple
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xff303030), width: 1),
      ),
      child: Text(
        "#$label",
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Color(0xffa06cd5),
          fontFamily: 'pretendard',
        ),
      ),
    );
  }
}
