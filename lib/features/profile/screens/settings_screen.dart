import 'package:depi_final_project/component/buttons/main_button.dart';
import 'package:depi_final_project/core/constant/app_images.dart';
import 'package:depi_final_project/core/routes/navigation.dart';
import 'package:depi_final_project/core/routes/routes.dart';
import 'package:depi_final_project/features/auth/data/model/user_model.dart';
import 'package:depi_final_project/features/auth/data/services/auth_service.dart';
import 'package:depi_final_project/features/auth/data/services/firestore_service.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  late Future<UserModel> userFuture;

  @override
  void initState() {
    super.initState();
    userFuture = _firestoreService.getCurrentUser();
  }

  Future<void> openEditProfile() async {
    await pushTo(context, Routes.editProfile);

    if (!mounted) return;

    setState(() {
      userFuture = _firestoreService.getCurrentUser();
    });
  }

  Future<void> logout() async {
    try {
      await _authService.logout();

      if (!mounted) return;
      context.go(Routes.welcome);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          'Settings',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.whiteColor,
          ),
        ),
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
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const Gap(16),

              FutureBuilder<UserModel>(
                future: userFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(
                        color: AppColors.tertiaryColor,
                      ),
                    );
                  }

                  if (snapshot.hasError || !snapshot.hasData) {
                    return const Text(
                      'Unable to load user information',
                      style: TextStyle(
                        color: AppColors.whiteColor,
                      ),
                    );
                  }

                  final user = snapshot.data!;

                  return Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.outlineColor.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 27,
                          backgroundImage: AssetImage(
                            AppImages.purpleGalaxy,
                          ),
                        ),
                        const Gap(13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.username,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.whiteColor,
                                ),
                              ),
                              const Gap(4),
                              Text(
                                user.email,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.greyColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: openEditProfile,
                          style: TextButton.styleFrom(
                            backgroundColor:
                            AppColors.secondaryColor.withValues(
                              alpha: 0.15,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 7,
                            ),
                            minimumSize: Size.zero,
                          ),
                          child: const Text(
                            'Edit',
                            style: TextStyle(
                              color: AppColors.tertiaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const Gap(18),

              _buildSectionTitle('ACCOUNT SETTINGS'),

              const Gap(8),

              _buildSettingsGroup([
                _buildSettingsTile(
                  icon: Icons.person_outline,
                  title: 'Edit Profile',
                  onTap: openEditProfile,
                ),
                _buildSettingsTile(
                  icon: Icons.lock_outline,
                  title: 'Change Password',
                  onTap: () => context.push(Routes.updatePassword),
                ),
              ]),

              const Gap(18),

              _buildSectionTitle('SUPPORT & INFORMATION'),

              const Gap(8),

              _buildSettingsGroup([
                _buildSettingsTile(
                  icon: Icons.help_outline,
                  title: 'Help & Support',
                  onTap: () {},
                ),
                _buildSettingsTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  onTap: () {},
                ),
                _buildSettingsTile(
                  icon: Icons.info_outline,
                  title: 'About RAVEX',
                  onTap: () {},
                  showArrow: false,
                  trailingText: 'v2.4.0',
                ),
              ]),

              const Spacer(),

              Padding(
                padding: const EdgeInsets.only(
                  bottom: 16,
                  top: 12,
                ),
                child: MainButtons(
                  text: 'Log Out',
                  height: 48,
                  bgColor: Colors.transparent,
                  textColor: AppColors.errorColor,
                  borderColor: AppColors.errorColor.withValues(
                    alpha: 0.6,
                  ),
                  bRadius: 13,
                  onPressed: logout,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.greyColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: AppColors.outlineColor.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i != children.length - 1)
              Divider(
                height: 1,
                thickness: 0.5,
                color: AppColors.outlineColor.withValues(
                  alpha: 0.4,
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool showArrow = true,
    String? trailingText,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 13,
      ),
      leading: Icon(
        icon,
        color: AppColors.tertiaryColor,
        size: 21,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.offWhite,
        ),
      ),
      trailing: trailingText != null
          ? Text(
        trailingText,
        style: const TextStyle(
          fontSize: 14,
          color: AppColors.greyColor,
        ),
      )
          : showArrow
          ? const Icon(
        Icons.arrow_forward_ios,
        size: 15,
        color: AppColors.outlineColor,
      )
          : null,
      onTap: onTap,
      visualDensity: const VisualDensity(vertical: -1),
    );
  }
}
