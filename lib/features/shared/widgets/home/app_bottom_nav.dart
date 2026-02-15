import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shqlee_free/features/auth/providers/account_type_provider.dart';
import 'package:shqlee_free/features/shared/providers/bottomnavigation/navigation_provider.dart';
// import 'package:shqlee_free/features/shared/widgets/login/login.dart';

// class AppBottomNavBar extends ConsumerWidget {
//   const AppBottomNavBar({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final currentIndex = ref.watch(navigationIndexProvider);
//     // 1. Watch the role we just created
//     // final role = ref.watch(userRoleProvider);
//     final role = ref.watch(userRoleProvider);

//     // If the role is reset to none during logout, return a placeholder
//     // to prevent the BottomNavigationBar from crashing
//     if (role == UserRole.none || role == null) {
//       return const SizedBox.shrink();
//     }

//     return BottomNavigationBar(
//       currentIndex: currentIndex,
//       onTap: (index) {
//         ref.read(navigationIndexProvider.notifier).state = index;
//       },
//       type: BottomNavigationBarType.fixed,
//       selectedItemColor: const Color(0xff8967B3),
//       unselectedItemColor: Colors.grey,
//       items: [
//         BottomNavigationBarItem(
//           icon: SvgPicture.asset('assets/icons/home - outline.svg'),
//           activeIcon: SvgPicture.asset('assets/icons/home - solid.svg'),
//           label: "Home",
//         ),
//         BottomNavigationBarItem(
//           icon: SvgPicture.asset('assets/icons/activity - outline.svg'),
//           activeIcon: SvgPicture.asset('assets/icons/activity - solid.svg'),
//           label: "Dashboard",
//         ),
//         // 2. Conditional Logic: Show Dashboard ONLY for Professionals
//         if (role == UserRole.professional)
//           BottomNavigationBarItem(
//             icon: SvgPicture.asset('assets/icons/heart - outline.svg'),
//             activeIcon: SvgPicture.asset('assets/icons/heart - solid (2).svg'),
//             label: "Favorites",
//           ),
//         BottomNavigationBarItem(
//           icon: SvgPicture.asset('assets/icons/user - outline.svg'),
//           activeIcon: SvgPicture.asset('assets/icons/user - solid.svg'),
//           label: "Account",
//         ),
//       ],
//     );
//   }
// }
class AppBottomNavBar extends ConsumerWidget {
  const AppBottomNavBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountType = ref.watch(accountTypeProvider);
    final currentIndex = ref.watch(navigationIndexProvider);

    // 1. If role is none or null, don't return a Scaffold.
    // Return an empty widget and let your Main Shell or AuthWrapper handle navigation.
    if (accountType == null) {
      return const SizedBox.shrink();
    }

    // 2. Build the list of items first so we can check the length
    final List<BottomNavigationBarItem> navItems = [
      BottomNavigationBarItem(
        icon: SvgPicture.asset('assets/icons/home - outline.svg'),
        activeIcon: SvgPicture.asset('assets/icons/home - solid.svg'),
        label: "Home",
      ),
      BottomNavigationBarItem(
        icon: SvgPicture.asset('assets/icons/activity - outline.svg'),
        activeIcon: SvgPicture.asset('assets/icons/activity - solid.svg'),
        label: "Dashboard",
      ),
      // Favorites ONLY for Professional
      if (accountType == 'professional')
        BottomNavigationBarItem(
          icon: SvgPicture.asset('assets/icons/heart - outline.svg'),
          activeIcon: SvgPicture.asset('assets/icons/heart - solid (2).svg'),
          label: "Favorites",
        ),
      BottomNavigationBarItem(
        icon: SvgPicture.asset('assets/icons/user - outline.svg'),
        activeIcon: SvgPicture.asset('assets/icons/user - solid.svg'),
        label: "Account",
      ),
    ];

    // 3. CRITICAL FIX: Ensure currentIndex is never larger than our current list
    // If it is, default to 0 to prevent the 'AssertionError'
    final safeIndex = currentIndex < navItems.length ? currentIndex : 0;

    return BottomNavigationBar(
      currentIndex: safeIndex, // Use the safe index
      onTap: (index) {
        ref.read(navigationIndexProvider.notifier).state = index;
      },
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xff8967B3),
      unselectedItemColor: Colors.grey,
      items: navItems,
    );
  }
}
