import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';

/// Widget untuk menampilkan notification badge
class NotificationBadge extends StatelessWidget {
  final int count;
  final VoidCallback? onTap;

  const NotificationBadge({super.key, required this.count, this.onTap});

  @override
  Widget build(BuildContext context) {
    if (count == 0) {
      return IconButton(
        icon: const Icon(Icons.notifications_outlined),
        onPressed: onTap,
      );
    }

    return Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: onTap,
        ),
        Positioned(
          right: 8,
          top: 8,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
            child: Center(
              child: Text(
                count > 99 ? '99+' : count.toString(),
                style: AppTextStyles.labelSemiBold.copyWith(
                  color: Colors.white,
                  fontSize: 10,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
