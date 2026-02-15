import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/features/auth/providers/user_provider.dart';
import 'package:shqlee_free/features/company/screens/dashboard/dashbord.dart';
import 'package:shqlee_free/features/company/screens/home/home_page.dart';
import 'package:shqlee_free/features/company/screens/profile/update_profile_screen.dart';
import 'package:shqlee_free/features/shared/providers/bottomnavigation/navigation_provider.dart';
import 'package:shqlee_free/features/shared/widgets/home/app_bottom_nav.dart';

class CompanyMainShell extends ConsumerWidget {
  const CompanyMainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen to the shared navigation index
    final selectedIndex = ref.watch(navigationIndexProvider);

    // Listen to the user state (company name, logo, etc.)
    final userAsync = ref.watch(userProvider);

    return userAsync.when(
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xff8967B3)),
        ),
      ),
      error: (err, stack) => Scaffold(
        body: Center(child: Text("Error loading company profile: $err")),
      ),
      data: (user) {
        // Screens specific to the Company/Employer Role
        final List<Widget> screens = [
          const CompanyHomePage(), // Tab 0: Job Management / Feed
          const CompanyDashboardScreen(),

          // Tab 1: Analytics / Applicants
          const UpdateProfileScreen(),
          // Tab 2: Company Profile
          Text('data'),
        ];

        return Scaffold(
          // IndexedStack preserves scroll state when switching tabs
          body: IndexedStack(index: selectedIndex, children: screens),
          // Your reusable nav bar (ensure it points to navigationIndexProvider)
          bottomNavigationBar: const AppBottomNavBar(),
        );
      },
    );
  }
}
