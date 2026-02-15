// widget/categories/category_card.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shqlee_free/data/models/category_model.dart';
import 'package:shqlee_free/features/auth/providers/user_provider.dart';
import 'package:shqlee_free/features/professional/providers/category/category_jobs_provider.dart';

// widget/categories/category_card.dart
class CategoryCard extends ConsumerWidget {
  final Category category;
  final VoidCallback onTap;

  const CategoryCard({super.key, required this.category, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);
    final user = userAsync.value;
    // 1. Properly watch the provider
    final jobDataAsync = ref.watch(categorytotalJobsProvider(category.slug));

    final subscribedIds = ref.watch(categorySubscriptionProvider);
    final isSubscribed = subscribedIds.contains(category.id);

    // 2. Get the count safely from the AsyncValue
    final String displayJobs = jobDataAsync.when(
      data: (result) => "${result.total} Jobs",
      loading: () => "... Jobs",
      error: (_, __) => "${category.totalJobs} Jobs", // Fallback to model
    );

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.black12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              category.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            // UPDATED DESCRIPTION SECTION
            Text(
              category.description.isNotEmpty
                  ? category.description
                  : "No description available for this category.", // Placeholder if empty
              maxLines: 2, // Limits length so the card doesn't get too tall
              overflow: TextOverflow.ellipsis, // Adds "..." if text is too long
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xff666666),
                height: 1.4, // Adds a little line spacing for readability
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                /// 🔹 Dynamic Jobs Count
                _buildCategoryMeta(displayJobs),

                const SizedBox(width: 8),

                /// 🔹 Dynamic Subs Count
                _buildCategoryMeta(
                  "${category.totalSubscribers + (isSubscribed ? 1 : 0)} Subs",
                ),

                const Spacer(),

                /// 🔔 Subscribe Bell
                if (user?.accountType != 'employer')
                  GestureDetector(
                    onTap: () => ref
                        .read(categorySubscriptionProvider.notifier)
                        .toggle(category.id),
                    child: SvgPicture.asset(
                      isSubscribed
                          ? 'assets/icons/bell-ring-solid.svg'
                          : 'assets/icons/bell-ring-outline.svg',
                      width: 20,
                      colorFilter: const ColorFilter.mode(
                        Color(0xffa06cd5),
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                // Small extra padding to ensure the bell isn't flush against the scrollbar
                const SizedBox(width: 8),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryMeta(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Color.fromARGB(255, 66, 65, 65)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, color: Color(0xff000000)),
      ),
    );
  }
}
