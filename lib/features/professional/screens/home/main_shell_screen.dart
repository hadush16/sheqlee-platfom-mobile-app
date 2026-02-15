import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/features/auth/providers/user_provider.dart';
import 'package:shqlee_free/features/shared/providers/bottomnavigation/navigation_provider.dart';
import 'package:shqlee_free/features/professional/screens/dashboard/dashbord.dart';
import 'package:shqlee_free/features/professional/screens/favorite/favorites_screen.dart';
import 'package:shqlee_free/features/professional/screens/profile/update_profile_screen.dart';
import 'package:shqlee_free/features/shared/widgets/home/app_bottom_nav.dart';
import 'home_page.dart';

class MainShellScreen extends ConsumerWidget {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(navigationIndexProvider);

    // Safety: Get username for HomePage
    final userAsync = ref.watch(userProvider);
    final String currentUsername = userAsync.maybeWhen(
      data: (user) => user?.name ?? "User",
      orElse: () => "User",
    );

    final List<Widget> screens = [
      HomePage(username: currentUsername),
      const DashboardScreen(), // This uses your filteredJobsProvider
      const FavoritesScreen(),
      const UpdateProfileScreen(),
    ];

    return Scaffold(
      // IndexedStack keeps your scroll position alive when switching tabs
      body: IndexedStack(index: selectedIndex, children: screens),
      // Just call the reusable bar here
      bottomNavigationBar: const AppBottomNavBar(),
    );
  }
}
