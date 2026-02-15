import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/features/company/providers/dashboadr/dashboard_provider.dart';
import 'package:shqlee_free/features/company/providers/my_company/my_compay_provider.dart';
import 'package:shqlee_free/features/professional/providers/companies/companies_provider.dart';
import 'package:shqlee_free/features/shared/widgets/home/app_sliver_header.dart';
import 'package:shqlee_free/features/shared/widgets/home/empty_job_widget.dart';
import 'package:shqlee_free/features/shared/widgets/home/job_card.dart';
import 'package:shqlee_free/features/shared/widgets/home/job_shimmer_loading.dart';

class CompanyDashboardScreen extends ConsumerWidget {
  const CompanyDashboardScreen({super.key});

  @override
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final companyAsync = ref.watch(companiesProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          const AppSliverHeader(),

          SliverFillRemaining(
            child: companyAsync.when(
              loading: () => const Center(child: FeatherSvgLoader()),

              error: (e, _) => Center(
                child: Text(
                  e.toString(),
                  style: const TextStyle(color: Colors.red),
                ),
              ),

              data: (company) {
                final dashboardJobsAsync = ref.watch(dashboardJobsProvider);

                return dashboardJobsAsync.when(
                  loading: () => const Center(child: FeatherSvgLoader()),
                  error: (e, _) => Center(
                    child: Text(
                      'Jobs Error: $e',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                  data: (jobs) {
                    if (jobs.isEmpty) {
                      return const EmptyStateWidget(
                        message: "No job posts yet",
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: jobs.length,
                      itemBuilder: (context, index) =>
                          JobCard(job: jobs[index]),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
