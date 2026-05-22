import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_dimensions.dart';

/// Custom text field widget matching Figma design
class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String placeholder;
  final String? prefixIconPath;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final bool isPassword;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.placeholder,
    this.prefixIconPath,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.isPassword = false,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.onChanged,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = false;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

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
          child: Text(widget.label, style: AppTextStyles.labelSemiBold),
        ),

        // Input Field
        Container(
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
          child: TextFormField(
            controller: widget.controller,
            obscureText: widget.obscureText || _obscureText,
            keyboardType: widget.keyboardType,
            inputFormatters: widget.inputFormatters,
            style: AppTextStyles.inputText,
            validator: widget.validator,
            onChanged: widget.onChanged,
            decoration: InputDecoration(
              hintText: widget.placeholder,
              hintStyle: AppTextStyles.inputPlaceholder,
              border: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorStyle: AppTextStyles.bodyMedium.copyWith(
                color: const Color(0xFFD32F2F), // Red color for error
                fontSize: 12,
                height: 1.5,
              ),
              contentPadding: EdgeInsets.only(
                left:
                    (widget.prefixIconPath != null || widget.prefixIcon != null)
                        ? 50
                        : 18,
                right:
                    (widget.suffixIcon != null || widget.isPassword) ? 50 : 18,
                top: 18,
                bottom: 18,
              ),
              prefixIcon:
                  widget.prefixIcon != null
                      ? Icon(
                        widget.prefixIcon,
                        size: 20,
                        color: AppColors.textTertiary,
                      )
                      : (widget.prefixIconPath != null
                          ? Padding(
                            padding: const EdgeInsets.only(left: 16, right: 16),
                            child: Image.asset(
                              widget.prefixIconPath!,
                              width: 16,
                              height: 16,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(
                                  widget.isPassword
                                      ? Icons.lock_outline
                                      : Icons.person_outline,
                                  size: 16,
                                  color: AppColors.textTertiary,
                                );
                              },
                            ),
                          )
                          : null),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 48,
                minHeight: 16,
              ),
              suffixIcon:
                  widget.isPassword
                      ? IconButton(
                        icon: Icon(
                          _obscureText
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: AppColors.textTertiary,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureText = !_obscureText;
                          });
                        },
                      )
                      : (widget.suffixIcon != null
                          ? Padding(
                            padding: const EdgeInsets.only(right: 16),
                            child: widget.suffixIcon,
                          )
                          : null),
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
