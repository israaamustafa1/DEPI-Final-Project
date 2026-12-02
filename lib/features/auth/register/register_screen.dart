import 'package:depi_final_project/component/buttons/main_button.dart';
import 'package:depi_final_project/core/constant/app_images.dart';
import 'package:depi_final_project/core/routes/navigation.dart';
import 'package:depi_final_project/core/routes/routes.dart';
import 'package:depi_final_project/features/auth/cubit/auth_cubit.dart';
import 'package:depi_final_project/features/auth/cubit/auth_state.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../widgets/custom_text_form_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _usernameAvailable = false;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _onUsernameChanged(String value) {
    setState(() {
      _usernameAvailable = value.trim().length >= 3;
    });
  }

  void _onCreateAccount() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().register(
        fullName: _nameController.text.trim(),
        username: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthStates>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Account created successfully!'),
            ),
          );

          pushTo(context, Routes.login);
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
                          const Gap(12),
                          const Gap(20),
                          const Text(
                            'Create Account',
                            style: TextStyle(
                              color: AppColors.whiteColor,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Gap(4),
                          Text(
                            'Begin your cosmic productivity journey.',
                            style: TextStyle(
                              color: AppColors.greyColor,
                              fontSize: 14,
                            ),
                          ),
                          const Gap(20),
                          CustomTextFormField(
                            label: 'Full Name',
                            hintText: 'Enter your full name',
                            controller: _nameController,
                            prefixIcon: Icons.person_outline,
                            keyboardType: TextInputType.name,
                            validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                          ),
                          const Gap(16),
                          CustomTextFormField(
                            label: 'Username',
                            hintText: 'Choose a username',
                            controller: _usernameController,
                            prefixIcon: Icons.alternate_email,
                            onChanged: _onUsernameChanged,
                            validator: (v) =>
                            (v == null || v.trim().length < 3)
                                ? 'At least 3 characters'
                                : null,
                          ),
                          if (_usernameAvailable)
                            _StatusMessage(
                              icon: Icons.check_circle_outline,
                              text: 'Username looks good',
                              color: AppColors.successColor,
                            ),
                          const Gap(16),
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
                            (v == null || v.length < 6)
                                ? 'At least 6 characters'
                                : null,
                          ),
                          const Gap(16),
                          CustomTextFormField(
                            label: 'Confirm Password',
                            hintText: 'Re-enter your password',
                            controller: _confirmController,
                            prefixIcon: Icons.lock_reset,
                            isPassword: true,
                            validator: (v) =>
                            v != _passwordController.text
                                ? 'Passwords do not match'
                                : null,
                          ),
                          const Gap(24),
                          MainButtons(
                            text: isLoading
                                ? 'Creating account...'
                                : 'Create Account',
                            onPressed:
                            isLoading ? () {} : _onCreateAccount,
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
                      Text(
                        'Already have an account? ',
                        style: TextStyle(
                          color: AppColors.greyColor,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          pushTo(context, Routes.login);
                        },
                        child: const Text(
                          'Login',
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

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const Gap(6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
