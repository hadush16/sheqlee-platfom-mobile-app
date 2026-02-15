import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shqlee_free/data/models/job.dart';
import 'package:shqlee_free/features/auth/providers/account_type_provider.dart';
import 'package:shqlee_free/features/shared/widgets/home/favotite_icon.dart';
import 'package:shqlee_free/features/shared/widgets/home/job_metadata_section.dart';
import 'package:shqlee_free/features/shared/widgets/login/backbutton.dart';
import 'package:timeago/timeago.dart' as timeago;

class JobDetailsScreen extends ConsumerStatefulWidget {
  final Job job;
  const JobDetailsScreen({super.key, required this.job});

  @override
  ConsumerState<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends ConsumerState<JobDetailsScreen> {
  bool isApplied = false;
  final ScrollController _scrollController = ScrollController();
  bool _showFavInHeader = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.offset > 80 && !_showFavInHeader) {
      setState(() => _showFavInHeader = true);
    } else if (_scrollController.offset <= 80 && _showFavInHeader) {
      setState(() => _showFavInHeader = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _showCustomSnackBar(BuildContext context, bool isApplied) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isApplied ? 'Applied successfully' : 'Application canceled',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
        backgroundColor: const Color(0xFF323232),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        margin: EdgeInsets.only(
          bottom: 70,
          left: MediaQuery.of(context).size.width * 0.25,
          right: MediaQuery.of(context).size.width * 0.19,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accountype = ref.watch(accountTypeProvider);

    // 1. Only show this specific Row if the user is a Professional

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: NestedScrollView(
          controller: _scrollController,
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                pinned: true,
                expandedHeight: 89,
                collapsedHeight: 60,
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.white,
                elevation: 0,
                automaticallyImplyLeading: false,
                // We use flexibleSpace but put our items in a Stack
                // OUTSIDE of the background property so they don't fade.
                flexibleSpace: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Back Button - Always Visible
                    Positioned(
                      left: 27,
                      bottom: 12, // Adjusted for collapsed view
                      child: AppBackButton(),
                    ),

                    // Title - Always Visible
                    Positioned(
                      bottom: 18,
                      child: Text(
                        "Job Details",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'pretendard',
                          color: Colors.black,
                        ),
                      ),
                    ),

                    // Favorite Button - Shows based on your existing scroll logic
                    if (_showFavInHeader)
                      Positioned(
                        right: 20,
                        bottom: 10,
                        child: FavoriteButton(jobId: widget.job.id),
                      ),
                  ],
                ),
              ),
            ];
          },
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 21),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: JobMetadataSection(
                        job: widget.job,
                        showRocketIcon: false,
                      ),
                    ),
                    Opacity(
                      opacity: _showFavInHeader ? 0.0 : 1.0,
                      child: FavoriteButton(jobId: widget.job.id),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  widget.job.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'pretendard',
                    color: Color(0xff000000),
                  ),
                ),
                Text(
                  timeago.format(widget.job.createdAt),
                  style: const TextStyle(
                    color: Color(0xff909090),
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.job.companyName,
                  style: const TextStyle(
                    color: Color(0xffa06cd5),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 23),
                _buildSection("", widget.job.shortDescription),
                // _buildSection(
                //   "Qualifications",
                //   widget.job.description, //details?.qualifications ?? "",
                // ),
                // _buildSection(
                //   "Experience",
                //   widget.job.details?.experience ?? "",
                // ),
                // _buildSection(
                //   "Skills & Knowledge",
                //   widget.job.details?.skills ?? [],
                // ),
                _buildSection(
                  "Description",
                  widget.job.description, //details?.description ?? "",
                ),
                _buildTagsSection(),
                const SizedBox(height: 30),
                if (accountype == 'professional')
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              isApplied = !isApplied;
                              _showCustomSnackBar(context, isApplied);
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isApplied
                                ? Colors.red
                                : const Color(0xffa06cd5),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: Text(
                            isApplied ? "Cancel Application" : "Apply",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: OutlinedButton(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(
                              color: Color(0xffa06cd5),
                              width: 2.4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: const Text(
                            "Share",
                            style: TextStyle(
                              color: Color(0xffa06cd5),
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, dynamic content) {
    if (content == null ||
        (content is String && content.isEmpty) ||
        (content is List && content.isEmpty)) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty) ...[
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
          ],
          if (content is List<String>)
            ...content.map(
              (point) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("— ", style: TextStyle(fontSize: 14)),
                    Expanded(
                      child: Text(
                        point,
                        style: TextStyle(
                          color: Colors.black.withOpacity(0.7),
                          height: 1.5,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else if (content is String)
            Text(
              content,
              style: TextStyle(
                color: Colors.black.withOpacity(0.7),
                height: 1.6,
                fontSize: 14,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildIconTag() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        color: Colors.black,
        shape: BoxShape.circle,
      ),
      child: SvgPicture.asset(
        'assets/icons/tag (1).svg',
        width: 19,
        // If the SVG is missing, use an Icon as a fallback:
        // child: const Icon(Icons.tag, color: Colors.white, size: 14),
      ),
    );
  }

  Widget _buildTextTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xff000000), width: 0.5),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xff303030),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildTagsSection() {
    // Access the job via widget.job
    final tags = widget.job.tagIds;

    // if (tags.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _buildIconTag(),

          // Only show text chips if there are tags
          if (tags.isNotEmpty)
            ...tags.map(
              (tag) => _buildTextTag(
                tag.name,
              ), // 👈 Access .name and use your styled method
            )
          else
            const Text(
              "No tags specified",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }
}
