import 'package:depi_final_project/component/buttons/main_button.dart';
import 'package:depi_final_project/features/auth/cubit/auth_cubit.dart';
import 'package:depi_final_project/features/auth/cubit/auth_state.dart';
import 'package:depi_final_project/features/auth/data/model/user_model.dart';
import 'package:depi_final_project/features/auth/data/services/firestore_service.dart';
import 'package:depi_final_project/features/auth/widgets/custom_text_form_field.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final usernameController = TextEditingController();
  final emailController = TextEditingController();

  final FirestoreService firestoreService = FirestoreService();

  UserModel? currentUser;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    try {
      final user = await firestoreService.getCurrentUser();

      if (!mounted) return;

      setState(() {
        currentUser = user;
        usernameController.text = user.username;
        emailController.text = user.email;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to load profile data.'),
        ),
      );
    }
  }

  void saveChanges() {
    if (!_formKey.currentState!.validate()) return;
    if (currentUser == null) return;

    context.read<AuthCubit>().updateProfile(
      username: usernameController.text,
    );
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthStates>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully.'),
            ),
          );

          context.pop(true);
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: const Text(
            'Edit Profile',
            style: TextStyle(
              color: AppColors.whiteColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          leading: IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(
              Icons.arrow_back,
              color: AppColors.whiteColor,
            ),
          ),
        ),
        body: SafeArea(
          child: isLoading
              ? const Center(
            child: CircularProgressIndicator(
              color: AppColors.tertiaryColor,
            ),
          )
              : currentUser == null
              ? const Center(
            child: Text(
              'Could not load profile.',
              style: TextStyle(color: AppColors.whiteColor),
            ),
          )
              : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.tertiaryColor,
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.tertiaryColor
                            .withValues(alpha: 0.3),
                        blurRadius: 15,
                      ),
                    ],
                  ),
                  child: const CircleAvatar(
                    backgroundColor:
                    AppColors.surfaceContainerColor,
                    child: Icon(
                      Icons.person,
                      size: 48,
                      color: AppColors.tertiaryColor,
                    ),
                  ),
                ),
                Gap(22),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.outlineColor
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        CustomTextFormField(
                          label: 'Username',
                          hintText: 'Enter your username',
                          controller: usernameController,
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Please enter a username';
                            }

                            if (value.trim().length < 3) {
                              return 'Username must be at least 3 characters';
                            }

                            return null;
                          },
                        ),
                        Gap(18),
                        TextFormField(
                          controller: emailController,
                          readOnly: true,
                          style: const TextStyle(
                            color: AppColors.greyColor,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Email',
                            labelStyle: const TextStyle(
                              color: AppColors.offWhite,
                            ),
                            filled: true,
                            fillColor:
                            AppColors.surfaceContainerColor,
                            prefixIcon: const Icon(
                              Icons.email_outlined,
                              color: AppColors.tertiaryColor,
                            ),
                            contentPadding:
                            const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 18,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.outlineColor,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.outlineColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),
                BlocBuilder<AuthCubit, AuthStates>(
                  builder: (context, state) {
                    final isUpdating = state is AuthLoading;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: MainButtons(
                        text: isUpdating
                            ? 'Saving...'
                            : 'Save Changes',
                        width: double.infinity,
                        height: 48,
                        bgColor: AppColors.primaryColor,
                        textColor: AppColors.whiteColor,
                        borderColor: AppColors.secondaryColor,
                        bRadius: 13,
                        onPressed:
                        isUpdating ? () {} : saveChanges,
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