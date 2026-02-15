import 'dart:io';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shqlee_free/features/company/providers/profile/company_profile_provider.dart';
import 'package:shqlee_free/features/company/screens/home/main_shell_screen.dart';
import 'package:shqlee_free/features/shared/widgets/login/app_primary_button.dart';
import 'package:shqlee_free/features/shared/widgets/login/backbutton.dart';
import 'package:shqlee_free/features/shared/widgets/profile/editable_text_form.dart';

class CompanyEditProfile extends ConsumerStatefulWidget {
  const CompanyEditProfile({super.key});

  @override
  ConsumerState<CompanyEditProfile> createState() => _CompanyEditProfileState();
}

class _CompanyEditProfileState extends ConsumerState<CompanyEditProfile> {
  // Local state for the loading indicator
  bool _isLoading = false;
  final List<String> sizeOptions = [
    '1-10',
    '11-50',
    '51-200',
    '201-500',
    '501+',
  ];

  //--- Profile Image Helper ---
  Future<void> _pickProfileImage() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowCompression: true,
      );

      // Add this logic to update the state
      if (result != null && result.files.single.path != null) {
        ref
            .read(companyProfileProvider.notifier)
            .updateProfileImage(result.files.single.path!);
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(companyProfileProvider);
    // VALIDATION: Button is active only if these are not empty
    bool isFormValid =
        profile.name.isNotEmpty &&
        profile.domain.isNotEmpty &&
        (profile.size.isNotEmpty) &&
        (profile.location.isNotEmpty);

    return GestureDetector(
      onTap: () {
        FocusScopeNode currentFocus = FocusScope.of(context);
        if (!currentFocus.hasPrimaryFocus) {
          currentFocus.unfocus();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: false,

        body: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  expandedHeight: 120,
                  toolbarHeight: 120,
                  backgroundColor: Colors.white,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  automaticallyImplyLeading: false,
                  flexibleSpace: LayoutBuilder(
                    builder: (context, constraints) {
                      double currentHeight = constraints.biggest.height;
                      double collapsePercent = ((120 - currentHeight) / 40)
                          .clamp(0.0, 1.0);
                      double fontSize = 16 - (collapsePercent * 4);

                      return FlexibleSpaceBar(
                        titlePadding: EdgeInsets.zero,
                        background: Container(color: Colors.white),
                        title: Stack(
                          children: [
                            Positioned(
                              top: 80,
                              left: 26,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppBackButton(
                                    onTap: () {
                                      Navigator.pushAndRemoveUntil(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const CompanyMainShell(),
                                        ), // Replace 'HomePage' with your actual Home class name
                                        (route) => false,
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    "Edit Profile",
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: fontSize,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- PROFILE IMAGE (Locally handled) ---
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 40,
                              backgroundColor: Colors.grey[200],
                              backgroundImage: profile.profileImagePath != null
                                  ? FileImage(File(profile.profileImagePath!))
                                  : null,
                              child: profile.profileImagePath == null
                                  ? SvgPicture.asset(
                                      'assets/icons/settings - alt2 (2).svg',
                                    )
                                  : null,
                            ),
                            TextButton(
                              onPressed: _pickProfileImage,
                              child: Text(
                                profile.profileImagePath == null
                                    ? "add Logo"
                                    : "Change Logo",
                              ),
                            ),
                          ],
                        ),
                        // 1. Company Name
                        CustomProfileField(
                          label: "Company name ",
                          hint: "Sheqlee Co., Ltd.",
                          initialValue:
                              profile.name, // Use .name from CompanyModel
                          isRequired: true,
                          onChanged: (v) => ref
                              .read(companyProfileProvider.notifier)
                              .updateName(v),
                        ),

                        // 2. Domain
                        CustomProfileField(
                          label: "Domain *",
                          hint: "https://sheqlee.com/",
                          initialValue: profile.domain,
                          isRequired: true,
                          onChanged: (v) => ref
                              .read(companyProfileProvider.notifier)
                              .updateDomain(v),
                        ),

                        // 3. Description
                        CustomProfileField(
                          label: "Description",
                          hint: "Brief description of the company",
                          initialValue: profile.description,
                          maxLines: 4,
                          maxLength: 256,
                          showScrollbar: true, // <--- Only true here
                          onChanged: (v) => ref
                              .read(companyProfileProvider.notifier)
                              .updateDescription(v),
                        ),

                        // DROPDOWN SIZE
                        const SizedBox(height: 8),
                        // --- Company Size Dropdown ---
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xffD0D0D0),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // 1. Label inside the box
                                Text.rich(
                                  TextSpan(
                                    text: "Company size",
                                    style: const TextStyle(
                                      color: Color(0xffA0A0A0),
                                      fontSize: 13,
                                      fontFamily: 'pretendard',
                                      fontWeight: FontWeight.w500,
                                    ),
                                    children: [
                                      const TextSpan(
                                        text: ' *',
                                        style: TextStyle(
                                          color: Colors.red,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 2),
                                // 2. The Dropdown
                                DropdownButtonHideUnderline(
                                  child: DropdownButton2<String>(
                                    isExpanded: true,
                                    // Match the text style of your other fields (fontSize: 16 or 21)
                                    hint: Text(
                                      profile.size,
                                      style: TextStyle(
                                        fontSize:
                                            16, // Adjust to 21 if you want it exactly like the name field
                                        color: Colors.black,
                                        fontFamily: 'pretendard',
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    items: sizeOptions
                                        .map(
                                          (String item) =>
                                              DropdownMenuItem<String>(
                                                value: item,
                                                child: Text(
                                                  item,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontFamily: 'pretendard',
                                                  ),
                                                ),
                                              ),
                                        )
                                        .toList(),
                                    onChanged: (value) {
                                      if (value != null) {
                                        ref
                                            .read(
                                              companyProfileProvider.notifier,
                                            )
                                            .updateSize(value);
                                      }
                                    },
                                    // We remove the internal button decoration since the Container handles it
                                    buttonStyleData: const ButtonStyleData(
                                      height:
                                          30, // Smaller height because it's inside a Column
                                      padding: EdgeInsets.zero,
                                    ),
                                    dropdownStyleData: DropdownStyleData(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    menuItemStyleData: const MenuItemStyleData(
                                      height: 45,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // 5. HQ Location
                        CustomProfileField(
                          label: "HQ location",
                          hint: "City, Country",
                          initialValue: profile.location,
                          onChanged: (v) => ref
                              .read(companyProfileProvider.notifier)
                              .updateLocation(v),
                        ),

                        // --- UPDATE BUTTON ROW ---
                        const SizedBox(height: 300),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // 3. The Fixed Button
            Positioned(
              //top: 100,
              left: 25,
              right: 25,
              bottom: 55, // Your specific height from bottom
              child: AppPrimaryButton(
                text: "Update profile",
                enabled: isFormValid,
                loading: _isLoading,
                onPressed: isFormValid
                    ? () async {
                        setState(() => _isLoading = true);
                        final success = await ref
                            .read(companyProfileProvider.notifier)
                            .saveProfile();
                        if (success && mounted) {
                          Navigator.pop(context);
                        }
                        setState(() => _isLoading = false);
                      }
                    : null,
              ),
            ),
            // ),
          ],
        ),
      ),
    );
  }
}
