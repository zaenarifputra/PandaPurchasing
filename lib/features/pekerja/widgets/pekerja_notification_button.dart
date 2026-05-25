import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/ui_provider.dart';

class PekerjaNotificationButton extends ConsumerWidget {
  const PekerjaNotificationButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showBadge = ref.watch(pekerjaNotificationBadgeProvider);

    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Stack(
        alignment: Alignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, size: 26),
            color: AppColors.textPrimary,
            onPressed: () {
              ref.read(pekerjaNotificationBadgeProvider.notifier).state = false;
              ref.read(showNotifikasiProvider.notifier).state = true;
            },
          ),
          if (showBadge)
            Positioned(
              right: 10,
              top: 10,
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.4),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
