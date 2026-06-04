import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/route_constants.dart';

class OwnerBottomNav extends StatefulWidget {
  final int currentIndex;

  const OwnerBottomNav({super.key, required this.currentIndex});

  @override
  State<OwnerBottomNav> createState() => _OwnerBottomNavState();
}

class _OwnerBottomNavState extends State<OwnerBottomNav> {
  bool _isNavigating = false;

  void _handleNavigation(BuildContext context, String route, int index) async {
    // Prevent rapid tapping
    if (_isNavigating) return;

    // Don't navigate if already on this page
    if (widget.currentIndex == index) return;

    setState(() => _isNavigating = true);

    // Check if route is implemented
    final implementedRoutes = [
      RouteConstants.dashboardOwner,
      RouteConstants.transaction,
      RouteConstants.restock,
      RouteConstants.stokRusak,
      RouteConstants.manajemenProduk,
    ];

    if (implementedRoutes.contains(route)) {
      context.go(route);
    } else {
      _showComingSoonDialog(context);
    }

    // Reset navigation flag immediately (no transition)
    await Future.delayed(const Duration(milliseconds: 100));
    if (mounted) {
      setState(() => _isNavigating = false);
    }
  }

  void _showComingSoonDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder:
          (dialogContext) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.construction,
                      color: Colors.orange[700],
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Sedang Dikembangkan',
                    style: AppTextStyles.heading2.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Fitur ini sedang dalam pengerjaan dan akan segera hadir.',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.grey[600],
                      fontSize: 14,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[600],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'OK',
                        style: AppTextStyles.labelSemiBold.copyWith(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                context: context,
                icon: Icons.dashboard_outlined,
                activeIcon: Icons.dashboard,
                label: 'Dashboard',
                index: 0,
                route: RouteConstants.dashboardOwner,
              ),
              _buildNavItem(
                context: context,
                icon: Icons.receipt_long_outlined,
                activeIcon: Icons.receipt_long,
                label: 'Transaksi',
                index: 1,
                route: RouteConstants.transaction,
              ),
              _buildNavItem(
                context: context,
                icon: Icons.add_shopping_cart_outlined,
                activeIcon: Icons.add_shopping_cart,
                label: 'Restock',
                index: 2,
                route: RouteConstants.restock,
              ),
              _buildNavItem(
                context: context,
                icon: Icons.broken_image_outlined,
                activeIcon: Icons.broken_image,
                label: 'Stok Rusak',
                index: 3,
                route: RouteConstants.stokRusak,
              ),
              _buildNavItem(
                context: context,
                icon: Icons.inventory_2_outlined,
                activeIcon: Icons.inventory_2,
                label: 'Produk',
                index: 4,
                route: RouteConstants.manajemenProduk,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
    required String route,
  }) {
    final isActive = widget.currentIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => _handleNavigation(context, route, index),
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
          decoration: BoxDecoration(
            color:
                isActive
                    ? AppColors.primary.withValues(alpha: 0.08)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isActive ? activeIcon : icon,
                color: isActive ? AppColors.primary : AppColors.textSecondary,
                size: 23,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isActive ? AppColors.primary : AppColors.textSecondary,
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                  height: 1.05,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
