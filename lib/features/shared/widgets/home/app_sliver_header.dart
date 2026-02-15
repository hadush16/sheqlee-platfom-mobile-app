import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/features/auth/providers/account_type_provider.dart';
import 'package:shqlee_free/features/auth/providers/user_provider.dart'
    hide accountTypeProvider;
import 'package:shqlee_free/features/company/providers/my_company/my_compay_provider.dart';
import 'package:shqlee_free/features/company/screens/profile/edit_profile.dart';
import 'package:shqlee_free/features/professional/providers/profile/edit_profile_provider.dart';
import 'package:shqlee_free/features/professional/screens/profile/edit_profile.dart';
import 'package:shqlee_free/features/shared/widgets/profile/app_avatar.dart'; // <--- Check this path

class AppSliverHeader extends ConsumerWidget {
  final GlobalKey<ScaffoldState>? scaffoldKey;
  //final String username;

  const AppSliverHeader({super.key, this.scaffoldKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.of(context).size;
    final profile = ref.watch(profileProvider);
    final userAsync = ref.watch(userProvider);
    final companyAsync = ref.watch(myCompanyProvider);
    final accountype = ref.watch(
      accountTypeProvider,
    ); // Assuming this provider exists
    return SliverAppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      pinned: true,
      expandedHeight: 140,
      collapsedHeight: 80,
      elevation: 0,
      automaticallyImplyLeading: false,
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final t = ((170.0 - constraints.biggest.height) / (170.0 - 80.0))
              .clamp(0.0, 1.0);

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        // Open the drawer using the GlobalKey
                        if (scaffoldKey?.currentState != null) {
                          scaffoldKey!.currentState!.openDrawer();
                        } else {
                          // Fallback if key wasn't passed correctly
                          Scaffold.of(context).openDrawer();
                        }
                      },
                      child: Transform.scale(
                        scale: 0.9 - (0.1 * t),
                        child: AppAvatar(
                          radius: size.width * 0.09,
                          imageUrl: null,
                          localFilePath: profile.profileImagePath,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // userAsync.when(
                        //   data: (user) => Text(
                        //     style: TextStyle(
                        //       fontSize: lerpDouble(size.width * 0.06, 10, t),
                        //       fontWeight: FontWeight.bold,
                        //       fontFamily: 'pretendard',
                        //     ),
                        //     "Welcome, ${user?.name ?? 'Muruts Yifter'}",
                        //   ),
                        //   loading: () => const Text("Welcome..."),
                        //   error: (err, stack) => const Text("Welcome!"),
                        // ),
                        userAsync.when(
                          data: (user) {
                            // 2. Logic to determine what text to show
                            String welcomeName = user?.name ?? 'Muruts Yifter';

                            if (accountype == 'employer') {
                              // If employer, try to get the company name from the company provider
                              welcomeName = companyAsync.maybeWhen(
                                data: (company) =>
                                    company?.name ??
                                    '', // Fallback to a default if name is null
                                orElse: () => user?.name ?? 'Loading...',
                              );
                            }

                            return Text(
                              "Welcome, $welcomeName",
                              style: TextStyle(
                                fontSize: lerpDouble(size.width * 0.06, 10, t),
                                fontWeight: FontWeight.bold,
                                fontFamily: 'pretendard',
                              ),
                            );
                          },
                          loading: () => const Text("Welcome..."),
                          error: (err, stack) => const Text("Welcome!"),
                        ),
                        if (t < 0.5) // Only show when expanded
                          TextButton(
                            child: Text(
                              "Edit profile",
                              style: TextStyle(
                                color: const Color(0xffa06cd5),
                                fontSize: 12,
                                fontFamily: 'pretendard',
                              ),
                            ),
                            onPressed: () {
                              // CONDITIONAL ROUTING
                              Widget destinationPage;
                              if (accountype == 'employer') {
                                destinationPage =
                                    const CompanyEditProfile(); // Your new class name
                              } else {
                                destinationPage =
                                    const EditProfilePage(); // Professional page
                              }
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => destinationPage,
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
