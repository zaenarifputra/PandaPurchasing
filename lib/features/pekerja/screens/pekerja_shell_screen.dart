import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/service_providers.dart';
import '../providers/ui_provider.dart';
import 'pekerja_dashboard_screen.dart';
import 'kasir_screen.dart';
import 'riwayat_screen.dart';
import 'produk_screen.dart';
import 'notifikasi_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../providers/stock_provider.dart';
import '../../../providers/product_provider.dart';
import '../../../providers/transaction_provider.dart';
import '../providers/notification_provider.dart';
import '../../settings/screens/settings_screen.dart';

/// Shell screen yang membungkus semua tab Pekerja.
/// Mengelola bottom navigation bar dan IndexedStack untuk
/// 4 tab: Dashboard, Kasir, Riwayat, Produk.
/// Ketika notifikasi aktif, overlay NotifikasiScreen di atas tab.
class PekerjaShellScreen extends ConsumerStatefulWidget {
  const PekerjaShellScreen({super.key});

  @override
  ConsumerState<PekerjaShellScreen> createState() => _PekerjaShellScreenState();
}

class _PekerjaShellScreenState extends ConsumerState<PekerjaShellScreen> {
  RealtimeChannel? _workerChannel;

  final List<Widget> _screens = const [
    PekerjaDashboardScreen(),
    KasirScreen(),
    RiwayatScreen(),
    ProdukScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureAuthRestored();
    });
    _setupRealtimeListeners();
  }

  Future<void> _ensureAuthRestored() async {
    if (ref.read(currentUserProvider) != null) return;

    await ref
        .read(authProvider.notifier)
        .checkAuthStatus()
        .timeout(const Duration(seconds: 5), onTimeout: () {});
    if (!mounted) return;

    if (ref.read(currentUserProvider) == null) {
      final hasLocalSession = await ref
          .read(sessionServiceProvider)
          .isSessionValid()
          .timeout(const Duration(milliseconds: 800), onTimeout: () => false);
      if (!mounted) return;

      if (!hasLocalSession) {
        context.go(RouteConstants.login);
      }
    }
  }

  void _setupRealtimeListeners() {
    _workerChannel = Supabase.instance.client
        .channel('public:worker_screens')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'transaksi',
          callback: (payload) {
            if (mounted) {
              ref.invalidate(allTransactionsProvider);
              ref.invalidate(pekerjaNotificationsProvider);
              ref.read(pekerjaNotificationBadgeProvider.notifier).state = true;
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'stok_bahan',
          callback: (payload) {
            if (mounted) {
              ref.invalidate(allStockItemsProvider);
              ref.invalidate(criticalStockItemsProvider);
              ref.read(pekerjaNotificationBadgeProvider.notifier).state = true;
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'restock_log',
          callback: (payload) {
            if (mounted) {
              ref.invalidate(allStockItemsProvider);
              ref.invalidate(criticalStockItemsProvider);
              ref.read(pekerjaNotificationBadgeProvider.notifier).state = true;
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'stok_rusak',
          callback: (payload) {
            if (mounted) {
              ref.invalidate(allStockItemsProvider);
              ref.invalidate(criticalStockItemsProvider);
              ref.read(pekerjaNotificationBadgeProvider.notifier).state = true;
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'produk',
          callback: (payload) {
            if (mounted) {
              ref.invalidate(productsProvider);
              ref.invalidate(productsByCategoryProvider);
              ref.invalidate(filteredProductsProvider);
              ref.read(pekerjaNotificationBadgeProvider.notifier).state = true;
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'product_categories',
          callback: (payload) {
            if (mounted) {
              ref.invalidate(categoriesProvider);
              ref.invalidate(productsProvider);
              ref.invalidate(productsByCategoryProvider);
              ref.invalidate(filteredProductsProvider);
              ref.read(pekerjaNotificationBadgeProvider.notifier).state = true;
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'app_notifications',
          callback: (payload) {
            if (mounted) {
              ref.invalidate(pekerjaNotificationsProvider);
              ref.read(pekerjaNotificationBadgeProvider.notifier).state = true;
            }
          },
        );
    _workerChannel?.subscribe();
  }

  @override
  void dispose() {
    _workerChannel?.unsubscribe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showNotif = ref.watch(showNotifikasiProvider);
    final showSettings = ref.watch(showSettingsProvider);
    final selectedIndex = ref.watch(pekerjaShellIndexProvider);

    return Scaffold(
      body:
          showSettings
              ? SettingsScreen(
                onBack: () {
                  ref.read(showSettingsProvider.notifier).state = false;
                },
              )
              : showNotif
              ? const NotifikasiScreen()
              : IndexedStack(index: selectedIndex, children: _screens),
      bottomNavigationBar:
          (showSettings || showNotif) ? null : _buildBottomNavigationBar(),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                icon: Icons.dashboard_outlined,
                activeIcon: Icons.dashboard,
                label: 'Dashboard',
                index: 0,
              ),
              _buildNavItem(
                icon: Icons.receipt_long_outlined,
                activeIcon: Icons.receipt_long,
                label: 'Kasir',
                index: 1,
              ),
              _buildNavItem(
                icon: Icons.history_outlined,
                activeIcon: Icons.history,
                label: 'Riwayat',
                index: 2,
              ),
              _buildNavItem(
                icon: Icons.inventory_2_outlined,
                activeIcon: Icons.inventory_2,
                label: 'Produk',
                index: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
  }) {
    final showNotif = ref.watch(showNotifikasiProvider);
    final showSettings = ref.watch(showSettingsProvider);
    final selectedIndex = ref.watch(pekerjaShellIndexProvider);
    // Tidak ada tab yang aktif saat notifikasi atau settings ditampilkan
    final isSelected = !showNotif && !showSettings && selectedIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () {
          // Kalau sedang di notifikasi atau settings, tutup dulu lalu switch tab
          if (ref.read(showNotifikasiProvider)) {
            ref.read(showNotifikasiProvider.notifier).state = false;
          }
          if (ref.read(showSettingsProvider)) {
            ref.read(showSettingsProvider.notifier).state = false;
          }
          ref.read(pekerjaShellIndexProvider.notifier).state = index;
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? AppColors.primary.withValues(alpha: 0.08)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color:
                      isSelected ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
