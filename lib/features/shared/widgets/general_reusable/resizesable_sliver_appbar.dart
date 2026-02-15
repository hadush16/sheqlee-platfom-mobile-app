import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shqlee_free/features/shared/screens/tags/tags_search_screen.dart';

import 'package:shqlee_free/features/shared/widgets/login/backbutton.dart';

class DynamicSliverHeader extends SliverPersistentHeaderDelegate {
  final String title;
  final bool showSearch;
  final Widget? metadata; // Pass the "Jobs/Subs" row here
  DynamicSliverHeader({
    required this.title,
    required this.showSearch,
    this.metadata,
  });

  @override
  double get maxExtent => 190.0;

  @override
  double get minExtent => 150;

  @override
  bool shouldRebuild(covariant DynamicSliverHeader oldDelegate) =>
      title != oldDelegate.title || showSearch != oldDelegate.showSearch;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    // final double currentHeight = (maxExtent - shrinkOffset).clamp(
    //   minExtent,
    //   maxExtent,
    // );
    final double progress = (shrinkOffset / (maxExtent - minExtent)).clamp(
      0.0,
      1.0,
    );

    final double rowTop = 89 + (30 - 89) * progress;
    final double metadataTop = rowTop + 35 + (25 + (10 - 25) * progress);
    //const double fixedHorizontalPadding = 25.0;

    return Material(
      color: Colors.white,
      elevation: progress > 0.9 ? 2 : 0, // Add slight shadow when pin
      surfaceTintColor: Colors.white,
      child: Stack(
        // height: currentHeight,
        // color: Colors.white,
        // padding: EdgeInsets.only(
        //   // top: currentTop,
        //   left: fixedHorizontalPadding,
        //   right: fixedHorizontalPadding,
        // ),

        // We use a StatefulWidget here to handle the toggle between Title and Search
        // child: Column(
        //   mainAxisSize: MainAxisSize.min,
        //   crossAxisAlignment: CrossAxisAlignment.start,
        //   children: [
        //     //SizedBox(height: topGap),
        //     HeaderContentRow(
        //       title: title,
        //       showSearch: showSearch,
        //       progress: progress,
        //     ),
        //     // FLOAT EFFECT: Only show metadata when scrolling up
        //     if (metadata != null)
        //       Opacity(
        //         opacity: progress > 0.7
        //             ? 1.0
        //             : 0.0, // Fades in near the end of scroll
        //         child: Padding(
        //           padding: const EdgeInsets.only(
        //             left: 60,
        //             top: 2,
        //           ), // Align under Title text
        //           child: metadata!,
        //         ),
        //       ),
        //   ],
        // ),
        children: [
          // THE ROW (Back button and Title)
          Positioned(
            top: rowTop,
            left: 25,
            right: 25,
            child: HeaderContentRow(
              title: title,
              showSearch: showSearch,
              progress: progress,
            ),
          ),

          // THE METADATA (Category Name / Pills)
          if (metadata != null)
            Positioned(
              top: metadataTop,
              left: 25, // Aligns under the Title text (25 padding + 60 offset)
              right: 25,
              child: Opacity(
                opacity: progress > 0.2 ? 1.0 : 0.0, // Fades in as you scroll
                child: metadata!,
              ),
            ),
        ],
      ),
    );
  }

  double? lerpDouble(num a, num b, double t) => a + (b - a) * t;
}

class HeaderContentRow extends StatefulWidget {
  final String title;
  final bool showSearch;
  final double progress;

  const HeaderContentRow({
    super.key,
    required this.title,
    required this.showSearch,
    required this.progress,
  });

  @override
  State<HeaderContentRow> createState() => _HeaderContentRowState();
}

class _HeaderContentRowState extends State<HeaderContentRow> {
  bool isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 1. Back Button - Always stays on the left
        const Padding(
          padding: EdgeInsets.only(left: 5.0),
          child: AppBackButton(),
        ),

        const SizedBox(
          width: 20,
        ), // Reduced from 60 to allow room for TextField
        // 2. Center Piece (Title or Search Field)
        Expanded(
          child: isSearching
              ? TextField(
                  controller: _searchController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: "Search tags...",
                    border: InputBorder.none,
                    hintStyle: TextStyle(
                      fontFamily: 'pretendard',
                      fontSize: 16,
                    ),
                  ),
                  style: const TextStyle(
                    fontFamily: 'pretendard',
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                )
              : Text(
                  widget.title,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: widget.progress > 0.5
                        ? 17
                        : 19, // Smooth size transition
                    fontWeight: FontWeight.w600,
                    fontFamily: 'pretendard',
                  ),
                ),
        ),

        // 3. Right Action (Search Icon or Cancel Text)
        // if (widget.showSearch)
        //   GestureDetector(
        //     onTap: () {
        //       // Instead of toggling local state, navigate to the search screen
        //       Navigator.push(
        //         context,
        //         MaterialPageRoute(
        //           builder: (context) => const TagSearchScreen(),
        //         ),
        //       );
        //     },
        //     child: Padding(
        //       padding: const EdgeInsets.only(top: 2),
        //       child: isSearching
        //           ? const Text(
        //               "Cancel",
        //               style: TextStyle(
        //                 color: Color(0xffa06cd5),
        //                 fontWeight: FontWeight.w600,
        //                 fontFamily: 'pretendard',
        //               ),
        //             )
        //           : SvgPicture.asset(
        //               'assets/icons/search-alt2 (1).svg',
        //               width: 22,
        //               colorFilter: const ColorFilter.mode(
        //                 Color(0xffa06cd5),
        //                 BlendMode.srcIn,
        //               ),
        //             ),
        //     ),
        //   ),
        // 3. Right Action (Search Icon or Cancel Text)
        if (widget.showSearch)
          GestureDetector(
            onTap: () {
              setState(() {
                isSearching = !isSearching;
                if (isSearching) {
                  // Optional: If you still want to navigate to the separate screen
                  // when the icon is tapped, keep the Navigator here.
                  // Otherwise, just use the local toggle below.
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const TagSearchScreen(),
                    ),
                  ).then((_) {
                    // When returning from the search screen, reset the icon state
                    setState(() => isSearching = false);
                  });
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: isSearching
                  ? const Text(
                      "Cancel",
                      style: TextStyle(
                        color: Color(0xffa06cd5),
                        fontWeight: FontWeight.w600,
                        fontFamily: 'pretendard',
                      ),
                    )
                  : SvgPicture.asset(
                      'assets/icons/search-alt2 (1).svg',
                      width: 22,
                      colorFilter: const ColorFilter.mode(
                        Color(0xffa06cd5),
                        BlendMode.srcIn,
                      ),
                    ),
            ),
          ),
      ],
    );
  }
}
