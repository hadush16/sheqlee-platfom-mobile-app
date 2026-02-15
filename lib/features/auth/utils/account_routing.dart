import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/features/auth/providers/account_type_provider.dart';
import 'package:shqlee_free/features/auth/providers/logout_provider.dart';
import 'package:shqlee_free/features/company/screens/home/main_shell_screen.dart';
import 'package:shqlee_free/features/professional/screens/home/main_shell_screen.dart';
import 'package:shqlee_free/features/shared/widgets/login/login.dart';

void routeByAccountType(BuildContext context, WidgetRef ref) {
  final accountType = ref.read(accountTypeProvider);

  Widget target;

  if (accountType == 'employer' || accountType == 'company') {
    target = const CompanyMainShell();
  } else if (accountType == 'professional') {
    target = const MainShellScreen();
  } else {
    ref.read(authProvider).logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const IntroLoginScreen()),
      (_) => false,
    );
    return;
  }

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => target),
    (_) => false,
  );
}
