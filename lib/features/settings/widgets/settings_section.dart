import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_dimensions.dart';

/// Section header widget untuk settings
class SettingsSection extends StatelessWidget {
  final String title;

  const SettingsSection({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppDimensions.spacing4,
        bottom: AppDimensions.spacing4,
      ),
      child: Text(
        title,
        style: AppTextStyles.labelSemiBold.copyWith(fontSize: 16),
      ),
    );
  }
}
