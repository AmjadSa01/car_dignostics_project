import 'package:flutter/material.dart';
import '../../core/theme/app_design_tokens.dart';

class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = true,
  });

  final String label;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: filled ? 2 : 0,
          backgroundColor: filled ? const Color.fromRGBO(253, 253, 253, 1) : const Color.fromRGBO(0, 0, 0, 0),
          foregroundColor: const Color.fromRGBO(95, 112, 159, 1),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.buttonPill,
            side: const BorderSide(color: AppColors.primaryDark, width: 1.2),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class AppInputField extends StatelessWidget {
  const AppInputField({
    super.key,
    required this.hint,
    this.obscureText = false,
    this.controller,
    this.enabled = true,
  });

  final String hint;
  final bool obscureText;
  final TextEditingController? controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      enabled: enabled,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: const BorderSide(color: AppColors.stroke),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: const BorderSide(color: AppColors.stroke),
        ),
      ),
    );
  }
}
