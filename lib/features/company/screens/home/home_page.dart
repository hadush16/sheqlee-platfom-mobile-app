import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:shqlee_free/features/auth/providers/user_provider.dart';
import 'package:shqlee_free/features/company/providers/company_jobs_provider.dart';
import 'package:shqlee_free/features/professional/screens/fitter/filter_page.dart';
import 'package:shqlee_free/features/shared/widgets/general_reusable/app_drawer.dart';
import 'package:shqlee_free/features/shared/widgets/home/app_fab.dart';
import 'package:shqlee_free/features/shared/widgets/home/app_sliver_header.dart';
import 'package:shqlee_free/features/shared/widgets/home/empty_job_widget.dart';
import 'package:shqlee_free/features/shared/widgets/home/job_card.dart';
import 'package:shqlee_free/features/shared/widgets/home/job_shimmer_loading.dart';

class CompanyHomePage extends ConsumerStatefulWidget {
  const CompanyHomePage({super.key});

  @override
  ConsumerState<CompanyHomePage> createState() => _CompanyHomePageState();
}

class _CompanyHomePageState extends ConsumerState<CompanyHomePage> {
  final ScrollController _scrollController = ScrollController();
  IndicatorController? _refreshController;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // We need the ID here too. You can get it via ref.read
      final user = ref.read(userProvider).value;
      if (user != null) {
        ref.read(companyJobsProvider(user.id).notifier).fetchMoreJobs();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    //final jobsAsync = ref.watch(jobsProvider);
    final userAsync = ref.watch(userProvider);
    // 2. Extract the ID (or use an empty string if loading/null)
    final String currentCompanyId = userAsync.maybeWhen(
      data: (company) => company?.id ?? '',
      orElse: () => '',
    );
    // 3. Watch the jobs using that ID
    final jobsAsync = ref.watch(companyJobsProvider(currentCompanyId));
    final isFetchingMore = ref
        .watch(companyJobsProvider(currentCompanyId).notifier)
        .isFetchingMore;
    final bool showFab = jobsAsync.maybeWhen(
      data: (jobs) => jobs.isNotEmpty,
      orElse: () => false,
    );

    return Scaffold(
      key: _scaffoldKey, // 2. ASSIGN THE KEY
      backgroundColor: Colors.white,
      drawer: const AppDrawer(),
      floatingActionButton: AppFloatingActionButton(
        isVisible: showFab,
        heroTag: "home_fab",
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FilterScreen()),
          );
        },
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 10.0, bottom: 6),
        child: CustomRefreshIndicator(
          onRefresh: () {
            final user = ref.read(userProvider).value;
            return user != null
                ? ref.read(companyJobsProvider(user.id).notifier).refreshJobs()
                : Future.value();
          },
          builder: (context, child, controller) {
            _refreshController = controller;

            return Stack(
              children: [
                child,
                if (controller.value > 0)
                  Positioned(
                    top: 180,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Opacity(
                        opacity: controller.value.clamp(0.0, 1.0),

                        child: const FeatherSvgLoader(size: 35),
                      ),
                    ),
                  ),
              ],
            );
          },
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Company Header (Logo + Welcome)
              AppSliverHeader(scaffoldKey: _scaffoldKey),
              const SliverToBoxAdapter(
                child: Divider(
                  height: 1,

                  color: Color(0xFFEEEEEE),
                  indent: 20,
                  endIndent: 20,
                ),
              ),
              if (_refreshController != null)
                AnimatedBuilder(
                  animation: _refreshController!,
                  builder: (context, _) => SliverToBoxAdapter(
                    child: SizedBox(height: _refreshController!.value * 100),
                  ),
                ),

              // Job List content
              jobsAsync.when(
                skipLoadingOnReload: true,

                loading: () => const SliverFillRemaining(
                  hasScrollBody: true,
                  //child: FeatherSvgLoader()
                ),
                error: (err, _) => const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [EmptyStateWidget(), SizedBox(height: 10)],
                  ),
                ),
                data: (jobs) {
                  if (jobs.isEmpty) {
                    return const SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyStateWidget(),
                    );
                  }

                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => JobCard(job: jobs[index]),
                      childCount: jobs.length,
                    ),
                  );
                },
              ),

              if (isFetchingMore)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 60),

                    child: FeatherSvgLoader(size: 30),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }
}
