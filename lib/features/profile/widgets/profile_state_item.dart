import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class ProfileStatItem extends StatelessWidget {
  final String value;
  final String label;
  final bool isHighlighted;

  const ProfileStatItem({
    super.key,
    required this.value,
    required this.label,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: isHighlighted
                ? AppColors.tertiaryColor
                : AppColors.whiteColor,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        Gap(5),
        Text(
          label,
          style: TextStyle(
            color: AppColors.greyColor,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}