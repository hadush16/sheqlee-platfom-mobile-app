import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shqlee_free/features/auth/providers/account_type_provider.dart';

class AppFloatingActionButton extends ConsumerWidget {
  final VoidCallback onPressed;
  //final String iconPath;
  final bool isVisible;
  final String heroTag; // 1. Define the parameter

  const AppFloatingActionButton({
    super.key,
    required this.onPressed,
    //this.iconPath = 'assets/icons/search-alt2.svg',
    this.isVisible = true,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isVisible) return const SizedBox.shrink();
    // 1. Watch the user role
    final accountType = ref.watch(accountTypeProvider);
    final String iconPath = (accountType == 'employer')
        ? 'assets/icons/filter - alt2 (1).svg' // Change this to your company icon path
        : 'assets/icons/search-alt2.svg';
    return FloatingActionButton(
      backgroundColor: const Color(0xff8967B3),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
      onPressed: onPressed,
      heroTag: heroTag,
      child: SvgPicture.asset(
        iconPath,
        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
      ),
    );
  }
}
