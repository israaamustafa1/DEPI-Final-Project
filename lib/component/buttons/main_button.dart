import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';

class MainButtons extends StatelessWidget {
  const MainButtons({
    super.key,
    required this.text,
    this.width = double.infinity,
    this.height = 52,
    this.bgColor = AppColors.primaryColor,
    this.textColor = AppColors.whiteColor,
    this.borderColor,
    this.icon,
    this.fontSize = 16,
    this.bRadius = 16,
    required this.onPressed,
  });

  final double fontSize;
  final String text;
  final double width;
  final double height;
  final Color bgColor;
  final Color textColor;
  final Color? borderColor;
  final SvgPicture? icon;
  final double bRadius;
  final Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.zero,
          elevation: 0,
          backgroundColor: bgColor,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: borderColor ??
                  AppColors.secondaryColor.withValues(alpha: 0.5),
            ),
            borderRadius: BorderRadius.circular(bRadius),
          ),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              icon!,
              const Gap(7),
            ],
            Text(
              text,
              style: TextStyle(
                color: textColor,
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}