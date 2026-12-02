
import 'package:depi_final_project/component/buttons/main_button.dart';
import 'package:depi_final_project/features/auth/widgets/custom_text_form_field.dart';
import 'package:depi_final_project/features/auth/cubit/auth_cubit.dart';
import 'package:depi_final_project/features/auth/cubit/auth_state.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';

class UpdatePasswordScreen extends StatefulWidget {
  const UpdatePasswordScreen({super.key});

  @override
  State<UpdatePasswordScreen> createState() =>
      _UpdatePasswordScreenState();
}

class _UpdatePasswordScreenState extends State<UpdatePasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void updatePassword() {
    if (!_formKey.currentState!.validate()) return;

    if (newPasswordController.text !=
        confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('New passwords do not match.'),
        ),
      );
      return;
    }

    context.read<AuthCubit>().updatePassword(
      currentPassword: currentPasswordController.text,
      newPassword: newPasswordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthStates>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Password updated successfully.'),
            ),
          );

          context.pop();
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          leading: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: IconButton(
              onPressed: () => context.pop(),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surfaceContainerColor,
                shape: const CircleBorder(
                  side: BorderSide(
                    color: AppColors.outlineColor,
                  ),
                ),
              ),
              icon: const Icon(
                Icons.arrow_back,
                color: AppColors.whiteColor,
                size: 20,
              ),
            ),
          ),
          title: const Text(
            'Change Password',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.whiteColor,
            ),
          ),
        ),

        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const Spacer(),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.outlineColor.withValues(
                        alpha: 0.35,
                      ),
                    ),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        CustomTextFormField(
                          label: 'Current Password',
                          hintText: 'Enter current password',
                          controller: currentPasswordController,
                          isPassword: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter current password';
                            }
                            return null;
                          },
                        ),

                        const Gap(17),

                        CustomTextFormField(
                          label: 'New Password',
                          hintText: 'Enter new password',
                          controller: newPasswordController,
                          isPassword: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter new password';
                            }

                            if (value.length < 6) {
                              return 'Password must be at least 6 characters';
                            }

                            return null;
                          },
                        ),

                        const Gap(17),

                        CustomTextFormField(
                          label: 'Confirm New Password',
                          hintText: 'Re-enter new password',
                          controller: confirmPasswordController,
                          isPassword: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please confirm your password';
                            }

                            if (value != newPasswordController.text) {
                              return 'Passwords do not match';
                            }

                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                BlocBuilder<AuthCubit, AuthStates>(
                  builder: (context, state) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: MainButtons(
                        text: state is AuthLoading
                            ? 'Updating...'
                            : 'Update Password',
                        height: 48,
                        bgColor: AppColors.primaryColor,
                        textColor: AppColors.whiteColor,
                        borderColor: AppColors.secondaryColor,
                        bRadius: 13,
                        onPressed: state is AuthLoading
                            ? () {}
                            : updatePassword,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
