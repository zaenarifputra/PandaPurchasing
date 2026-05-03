import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_dimensions.dart';

/// Custom text field widget matching Figma design
class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String placeholder;
  final String? prefixIconPath;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.placeholder,
    this.prefixIconPath,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Padding(
          padding: const EdgeInsets.only(
            left: AppDimensions.spacing4,
            bottom: AppDimensions.spacing4,
          ),
          child: Text(label, style: AppTextStyles.labelSemiBold),
        ),

        // Input Field
        Container(
          height: AppDimensions.inputHeight,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            border: Border.all(color: AppColors.border, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 2,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style: AppTextStyles.inputText,
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: AppTextStyles.inputPlaceholder,
              border: InputBorder.none,
              contentPadding: EdgeInsets.only(
                left: prefixIconPath != null ? 50 : 18,
                right: suffixIcon != null ? 50 : 18,
                top: 18,
                bottom: 18,
              ),
              prefixIcon:
                  prefixIconPath != null
                      ? Padding(
                        padding: const EdgeInsets.only(left: 16, right: 16),
                        child: Image.asset(
                          prefixIconPath!,
                          width: 16,
                          height: 16,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              obscureText
                                  ? Icons.lock_outline
                                  : Icons.person_outline,
                              size: 16,
                              color: AppColors.textTertiary,
                            );
                          },
                        ),
                      )
                      : null,
              prefixIconConstraints: const BoxConstraints(
                minWidth: 48,
                minHeight: 16,
              ),
              suffixIcon:
                  suffixIcon != null
                      ? Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: suffixIcon,
                      )
                      : null,
              suffixIconConstraints: const BoxConstraints(
                minWidth: 48,
                minHeight: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
