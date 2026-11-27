import 'package:depi_final_project/component/buttons/main_button.dart';
import 'package:depi_final_project/core/constant/app_images.dart';
import 'package:depi_final_project/core/routes/navigation.dart';
import 'package:depi_final_project/features/auth/cubit/auth_cubit.dart';
import 'package:depi_final_project/features/auth/cubit/auth_state.dart';
import 'package:depi_final_project/features/auth/widgets/custom_text_form_field.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  void _sendResetLink() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().resetPassword(
        email: _emailController.text.trim(),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
      backgroundColor: AppColors.surfaceColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: BlocConsumer<AuthCubit, AuthStates>(
            listener: (context, state) {
              if (state is AuthSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Password reset link sent to your email!',
                    ),
                    backgroundColor: AppColors.successColor,
                  ),
                );
              } else if (state is AuthError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: AppColors.errorColor,
                  ),
                );
              }
            },
            builder: (context, state) {
              final isLoading = state is AuthLoading;
              return Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Gap(20),
                    Container(
                      height: 48,
                      width: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainerColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.secondaryColor,
                        ),
                      ),
                      child: const Icon(
                        Icons.lock_reset_rounded,
                        color: AppColors.tertiaryColor,
                        size: 28,
                      ),
                    ),
                    const Gap(25),
                    const Text(
                      'Forgot Password?',
                      style: TextStyle(
                        color: AppColors.offWhite,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Gap(20),
                    const Text(
                      'Enter your registered email address and we will send you a link to reset your password.',
                      style: TextStyle(
                        color: AppColors.greyColor,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                    const Gap(20),
                    CustomTextFormField(
                      label: 'Registered Email',
                      hintText: 'Enter your email',
                      controller: _emailController,
                      prefixIcon: Icons.mail_outline,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!RegExp(
                          r'^[\w.-]+@([\w-]+\.)+[\w-]{2,}$',
                        ).hasMatch(value.trim())) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const Gap(35),
                    MainButtons(
                      text: isLoading ? 'Sending...' : 'Send Reset Link',
                      height: 42,
                      bRadius: 11,
                      onPressed: isLoading ? () {} : _sendResetLink,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
