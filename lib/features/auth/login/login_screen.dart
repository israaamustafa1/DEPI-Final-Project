import 'package:depi_final_project/component/buttons/main_button.dart';
import 'package:depi_final_project/core/constant/app_images.dart';
import 'package:depi_final_project/core/routes/navigation.dart';
import 'package:depi_final_project/core/routes/routes.dart';
import 'package:depi_final_project/features/auth/cubit/auth_cubit.dart';
import 'package:depi_final_project/features/auth/cubit/auth_state.dart';
import 'package:depi_final_project/features/auth/widgets/custom_text_form_field.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadRememberMe();
  }

  Future<void> _loadRememberMe() async {
    final prefs = await SharedPreferences.getInstance();

    final rememberMe = prefs.getBool('rememberMe') ?? false;
    final savedEmail = prefs.getString('savedEmail') ?? '';

    if (!mounted) return;

    setState(() {
      _rememberMe = rememberMe;

      if (rememberMe) {
        _emailController.text = savedEmail;
      }
    });
  }

  Future<void> _saveRememberMe() async {
    final prefs = await SharedPreferences.getInstance();

    if (_rememberMe) {
      await prefs.setBool('rememberMe', true);
      await prefs.setString(
        'savedEmail',
        _emailController.text.trim(),
      );
    } else {
      await prefs.setBool('rememberMe', false);
      await prefs.remove('savedEmail');
    }
  }

  Future<void> _toggleRememberMe() async {
    setState(() {
      _rememberMe = !_rememberMe;
    });

    if (!_rememberMe) {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setBool('rememberMe', false);
      await prefs.remove('savedEmail');
    }
  }

  void _onLogin() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthStates>(
      listener: (context, state) async {
        if (state is AuthSuccess) {
          await _saveRememberMe();

          if (!context.mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Welcome back!'),
            ),
          );
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          appBar: AppBar(
            title: Image.asset(
              AppImages.logoWithIcon,
              width: 270,
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () {
                pop(context);
              },
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Form(
                      key: _formKey,
                      autovalidateMode:
                      AutovalidateMode.onUserInteraction,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Gap(120),
                          const Text(
                            'Welcome Back',
                            style: TextStyle(
                              color: AppColors.whiteColor,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Gap(20),
                          Text(
                            'Sign in to continue your quests and keep your streak alive.',
                            style: TextStyle(
                              color: AppColors.greyColor,
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                          const Gap(24),
                          CustomTextFormField(
                            label: 'Email',
                            hintText: 'Enter your email',
                            controller: _emailController,
                            prefixIcon: Icons.mail_outline,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) =>
                            (v == null || !v.contains('@'))
                                ? 'Enter a valid email'
                                : null,
                          ),
                          const Gap(16),
                          CustomTextFormField(
                            label: 'Password',
                            hintText: 'Enter your password',
                            controller: _passwordController,
                            prefixIcon: Icons.lock_outline,
                            isPassword: true,
                            validator: (v) =>
                            (v == null || v.isEmpty)
                                ? 'Enter your password'
                                : null,
                          ),
                          const Gap(14),
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [
                              GestureDetector(
                                onTap: _toggleRememberMe,
                                child: Row(
                                  children: [
                                    AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 150,
                                      ),
                                      width: 22,
                                      height: 22,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _rememberMe
                                            ? AppColors.primaryColor
                                            : Colors.transparent,
                                        border: Border.all(
                                          color: _rememberMe
                                              ? AppColors.primaryColor
                                              : AppColors.outlineColor,
                                        ),
                                      ),
                                      child: _rememberMe
                                          ? const Icon(
                                        Icons.check,
                                        size: 14,
                                        color: AppColors.whiteColor,
                                      )
                                          : null,
                                    ),
                                    const Gap(8),
                                    Text(
                                      'Remember Me',
                                      style: TextStyle(
                                        color: AppColors.greyColor,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  pushTo(context, Routes.resetPassword);
                                },
                                child: const Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    color: AppColors.tertiaryColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Gap(24),
                          MainButtons(
                            text: isLoading ? 'Logging in...' : 'Login',
                            onPressed: isLoading ? () {} : _onLogin,
                          ),
                          if (isLoading) ...[
                            const Gap(12),
                            const Center(
                              child: CircularProgressIndicator(),
                            ),
                          ],
                          const Gap(24),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: 20,
                    top: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'New to RAVEX? ',
                        style: TextStyle(
                          color: AppColors.greyColor,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          pushTo(context, Routes.register);
                        },
                        child: const Text(
                          'Register',
                          style: TextStyle(
                            color: AppColors.tertiaryColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}