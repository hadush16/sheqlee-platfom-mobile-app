import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/core/providers/auth_provider.dart';
import 'package:shqlee_free/features/shared/widgets/login/action_dialog.dart';
import 'package:shqlee_free/features/shared/widgets/login/login.dart';

class AuthUtils {
  static void showLogoutDialog(BuildContext context, WidgetRef ref) {
    showAppDialog(
      context: context,
      title: "Log out",
      // Keeps your exact design and line break
      message: "Are you sure you want to log \nout of your account?",
      actionText: "Log out",
      onConfirm: () async {
        final success = await ref.read(authProvider).logout();

        if (success) {
          if (context.mounted) {
            // Use pushAndRemoveUntil to wipe the navigation history
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => const Scaffold(body: IntroLoginScreen()),
              ),
              (route) => false, // This removes all previous screens
            );
          }
        } else {
          _showError(context, "Logout failed. Please try again.");
        }
      },
    );
  }

  static void _showError(BuildContext context, String msg) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
  }
}
