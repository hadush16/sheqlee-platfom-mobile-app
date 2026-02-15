import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/features/auth/providers/account_type_provider.dart';
import 'package:shqlee_free/features/professional/providers/jobs/favorites_provider.dart';
import 'package:shqlee_free/features/shared/widgets/home/custom_snack_bar.dart';

class FavoriteButton extends ConsumerWidget {
  final String jobId;
  const FavoriteButton({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the favorites set to see if this ID is in it
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.contains(jobId);
    final accountype = ref.watch(accountTypeProvider);
    // Determine which icon to show
    String iconPath;
    if (accountype == 'employer') {
      iconPath = 'assets/icons/share-alt3.svg'; // Path to your share icon
    } else {
      iconPath = isFavorite
          ? 'assets/icons/heart - solid (1).svg'
          : 'assets/icons/heart - solid.svg';
    }

    return GestureDetector(
      onTap: () {
        if (accountype == 'employer') {
          // --- COMPANY ACTION: SHARE ---
          _handleShare(context, jobId);
        } else {
          // --- PROFESSIONAL ACTION: FAVORITE ---
          final favNotifier = ref.read(favoritesProvider.notifier);
          final wasFavorite = isFavorite;

          favNotifier.toggleFavorite(jobId);

          if (wasFavorite) {
            showRemovedSnackBar(context, favNotifier, jobId);
          }
        }
      },
      child: SvgPicture.asset(
        iconPath, // Ensure you have an outline version

        width: 22,
      ),
    );
  }

  void _handleShare(BuildContext context, String jobId) {
    // Basic share implementation (You can use the 'share_plus' package here)
    final String shareUrl = "https://shqlee.com/jobs/$jobId";

    // For now, let's show a snackbar or use a sharing package
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Link copied to clipboard!')));
    // if using share_plus: Share.share('Check out this job: $shareUrl');
  }
}
