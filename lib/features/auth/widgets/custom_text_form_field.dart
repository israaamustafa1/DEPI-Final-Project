import 'package:flutter/material.dart';
import 'package:depi_final_project/utils/app_colors.dart';

class CustomTextFormField extends StatefulWidget {
  const CustomTextFormField({
    super.key,
    required this.hintText,
    required this.controller,
    this.label,
    this.isPassword = false,
    this.prefixIcon,
    this.validator,
    this.direction = TextDirection.ltr,
    this.maxLines = 1,
    this.keyboardType,
    this.onChanged,
  });

  final String hintText;
  final String? label;
  final IconData? prefixIcon;
  final TextEditingController controller;
  final bool isPassword;
  final FormFieldValidator<String>? validator;
  final TextDirection direction;
  final int maxLines;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  bool obscureText = true;

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      controller: widget.controller,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      validator: widget.validator,
      keyboardType: widget.keyboardType,
      onChanged: widget.onChanged,
      obscureText: widget.isPassword ? obscureText : false,
      cursorColor: AppColors.tertiaryColor,
      style:  TextStyle(
        color: AppColors.whiteColor,
        fontSize: 16,
      ),
      decoration: InputDecoration(
        hintTextDirection: widget.direction,
        hintText: widget.hintText,
        hintStyle:  TextStyle(color: AppColors.outlineColor),
        contentPadding:  EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        prefixIcon: widget.prefixIcon != null
            ? Icon(
          widget.prefixIcon,
          color: AppColors.tertiaryColor,
        )
            : null,
        suffixIcon: widget.isPassword
            ? IconButton(
          onPressed: () {
            setState(() {
              obscureText = !obscureText;
            });
          },
          icon: Icon(
            obscureText ? Icons.visibility_off : Icons.visibility,
            color: AppColors.outlineColor,
          ),
        )
            : null,
      ),
    );

    if (widget.label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            widget.label!,
            style: const TextStyle(
              color: AppColors.offWhite,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        field,
      ],
    );
  }
}