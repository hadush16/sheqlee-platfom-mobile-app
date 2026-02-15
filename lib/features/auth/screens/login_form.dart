import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shqlee_free/features/auth/providers/login_provider.dart';
import 'package:shqlee_free/features/auth/screens/send_code.dart';
import 'package:shqlee_free/features/auth/utils/account_routing.dart';
import 'package:shqlee_free/features/auth/utils/validator.dart';
import 'package:shqlee_free/features/shared/widgets/login/app_primary_button.dart';
import 'package:shqlee_free/features/shared/widgets/login/apptextformfield.dart';
import 'package:shqlee_free/features/shared/widgets/login/autherrorIndicator.dart';
import 'package:shqlee_free/features/shared/widgets/login/backbutton.dart';
import 'package:shqlee_free/features/shared/widgets/login/login.dart';
//import 'package:sheqlee/screens/home/home_page.dart';

class LoginFormScreen extends ConsumerStatefulWidget {
  const LoginFormScreen({super.key});
  @override
  ConsumerState<LoginFormScreen> createState() => _LoginFormScreenState();
}

class _LoginFormScreenState extends ConsumerState<LoginFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final FocusNode _passwordFocus = FocusNode();

  // String? _generalError;

  // void _handleLogin() async {
  //   final email = _emailController.text.trim();
  //   final password = _passwordController.text;

  //   // 1. Local validation
  //   if (email.isEmpty || password.isEmpty) {
  //     ref.read(loginProvider.notifier).state = ref
  //         .read(loginProvider)
  //         .copyWith(error: "Incorrect credentials");
  //     return;
  //   }

  //   // 2. Perform Login via Notifier
  //   final success = await ref.read(loginProvider.notifier).login();
  //   if (success) {
  //     routeByAccountType(context, ref);
  //   }
  //   print(
  //     "DEBUG: User Account Type is: ${ref.read(accountTypeProvider).toString()}",
  //   );
  // }
  String? _generalError; // Your variable

  void _handleLogin() async {
    // Reset error at start of new attempt
    setState(() {
      _generalError = null;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // 1. Local validation
    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _generalError = "Incorrect credentials";
      });
      // Also update provider so the rest of the app knows
      // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
      ref.read(loginProvider.notifier).state = ref
          .read(loginProvider)
          .copyWith(error: _generalError);
      return;
    }

    // 2. Perform Login via Notifier
    final success = await ref.read(loginProvider.notifier).login();

    if (success) {
      // ignore: use_build_context_synchronously
      routeByAccountType(context, ref);
    } else {
      // 3. Capture the error from the provider into your local string
      setState(() {
        _generalError = ref.read(loginProvider).error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    //final size = MediaQuery.of(context).size;
    // Assuming 'state' handles your obscureText and loading
    final state = ref.watch(loginProvider);

    final notifier = ref.read(loginProvider.notifier);
    final bool isFormValid =
        AppValidators.validateEmail(_emailController.text) == null &&
        AppValidators.validatePassword(_passwordController.text) == null;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),

      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- HEADER ----------
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 30,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),

                    AppBackButton(
                      onTap: () {
                        // 1. Close the keyboard
                        FocusScope.of(context).unfocus();

                        // 2. Check if there is a page to go back to
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        } else {
                          // 3. Fallback: If history is empty, go to Home instead of showing a black screen
                          // Replace 'BottomNavScreen' with whatever your main screen class is named
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const IntroLoginScreen(),
                            ),
                          );
                        }
                      },
                    ),
                    const SizedBox(
                      height: 5,
                    ), // Tight space between icon and Log in
                    const Text(
                      "Log in",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Pretendard',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              // ---------- FORM ----------
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Form(
                    key: _formKey,
                    child: // Inside your View...
                    Column(
                      children: [
                        AppTextField(
                          controller: _emailController,
                          //focusNode: _emailFocus,
                          hintText: "E-mail",
                          autofocus: true,

                          keyboardType: TextInputType.emailAddress,
                          hasError: _generalError != null,
                          onChanged: (v) {
                            if (_generalError != null) {
                              setState(() => _generalError = null);
                            }
                            notifier.setEmail(v);
                          },
                          suffixIcon: _emailController.text.isNotEmpty
                              ? IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  icon: SvgPicture.asset(
                                    'assets/icons/cancel - alt2.svg',
                                    width: 17,
                                    height: 17,
                                  ),
                                  onPressed: () {
                                    _emailController.clear();
                                    ref
                                        .read(loginProvider.notifier)
                                        .setEmail('');
                                  },
                                )
                              : null,
                        ),
                        const SizedBox(height: 30),
                        AppTextField(
                          controller: _passwordController,
                          hintText: "Password",
                          isPassword: true,
                          obscureText: state.obscure,
                          hasError: _generalError != null,
                          focusNode: _passwordFocus,

                          onChanged: (v) {
                            if (_generalError != null) {
                              setState(() => _generalError = null);
                            }
                            notifier.setPassword(v);
                          },
                        ),
                        const SizedBox(height: 26),
                        // 3. THE TOGGLE ROW
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: AuthErrorIndicator(
                                errorText: _generalError,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                // This triggers the Riverpod notifier to change state.obscure
                                notifier.toggleObscure();
                              },
                              child: Row(
                                children: [
                                  // Icon updates based on state.obscure
                                  SvgPicture.asset(
                                    state.obscure
                                        ? 'assets/icons/hide.svg'
                                        : 'assets/icons/seen.svg',
                                    width: 20,
                                    color: state.obscure
                                        ? Color((0xffC0C0C0))
                                        : Color(0xff8967B3),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    state.obscure ? 'Hidden' : 'Show',
                                    style: TextStyle(
                                      color: state.obscure
                                          ? Color(0xffC0C0C0)
                                          : Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ---------- BOTTOM SECTION ----------
              Column(
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PasswordReset(),
                        ),
                      );
                    },
                    child: const Text(
                      'Forgot password',
                      style: TextStyle(
                        color: Color(0xff8967B3),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 25,
                      right: 25,
                      bottom: 50,
                    ),
                    child: AppPrimaryButton(
                      text: 'Log in',
                      // Logic: Purple only if both
                      enabled: isFormValid,
                      // Button turns purple when valid  Shows spinner when true
                      loading: state.isLoading,
                      onPressed: () {
                        _handleLogin();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
