import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/route_constants.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/stock_provider.dart';
import '../../../models/auth_state_model.dart';
import '../../../models/stock_model.dart';
import '../providers/ui_provider.dart';

/// Pekerja Dashboard Screen
///
/// Dashboard khusus untuk Pekerja sesuai dengan Figma mockup.
/// Layout: AppBar (logo + lonceng), Greeting, Section Stok, Bottom Nav.
class PekerjaDashboardScreen extends ConsumerStatefulWidget {
  const PekerjaDashboardScreen({super.key});

  @override
  ConsumerState<PekerjaDashboardScreen> createState() =>
      _PekerjaDashboardScreenState();
}

class _PekerjaDashboardScreenState
    extends ConsumerState<PekerjaDashboardScreen> {

  DateTime _lastUpdated = DateTime.now();
  RealtimeChannel? _dashboardChannel;

  @override
  void initState() {
    super.initState();
    // Show welcome notification after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showWelcomeNotification();
    });

    // Listen to realtime changes for auto-refresh
    _dashboardChannel = Supabase.instance.client
        .channel('public:pekerja_dashboard')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'stok_bahan',
          callback: (payload) {
            if (mounted) {
              ref.invalidate(allStockItemsProvider);
              setState(() => _lastUpdated = DateTime.now());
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
              setState(() => _lastUpdated = DateTime.now());
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'transaksi',
          callback: (payload) {
            if (mounted) {
              ref.invalidate(allStockItemsProvider);
              setState(() => _lastUpdated = DateTime.now());
            }
          },
        );
    _dashboardChannel?.subscribe();
  }

  @override
  void dispose() {
    _dashboardChannel?.unsubscribe();
    super.dispose();
  }

  void _showWelcomeNotification() {
    final currentUser = ref.read(currentUserProvider);
    final hasShown = ref.read(hasShownWelcomeProvider);
    if (currentUser != null && !hasShown) {
      ref.read(hasShownWelcomeProvider.notifier).state = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Selamat datang, ${currentUser.namaLengkap}!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.green[600],
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + kToolbarHeight + 8,
            left: 16,
            right: 16,
            bottom:
                MediaQuery.of(context).size.height -
                (MediaQuery.of(context).padding.top + kToolbarHeight + 80),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 3),
          elevation: 6,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final stockItemsAsync = ref.watch(allStockItemsProvider);

    ref.listen<AuthState>(authProvider, (previous, next) {
      next.maybeWhen(
        unauthenticated: () {
          context.go(RouteConstants.login);
        },
        orElse: () {},
      );
    });

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _handleRefresh,
        child: stockItemsAsync.when(
          data: (stockItems) {
            // Convert StockItem models to Map format for existing cards
            final mappedItems = stockItems.map((item) {
              final status = item.isCritical ? 'kritis' : (item.isLow ? 'menipis' : 'aman');
              return {
                'name': item.name,
                'current': item.currentQuantity,
                'status': status,
                'unit': item.unit.displayName,
              };
            }).toList();

            // Items kritis/menipis untuk alert card
            final lowStockItems = mappedItems.where((item) => item['status'] == 'kritis' || item['status'] == 'menipis').toList();
            // Items grid (semua items)
            final gridItems = mappedItems;

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // === Greeting Section ===
                  _buildWelcomeSection(
                    currentUser?.namaLengkap ?? 'Pekerja',
                  ),

                  const SizedBox(height: 24),

                  // === Stok Bahan Baku Header ===
                  _buildStockHeader(),

                  const SizedBox(height: 16),

                  // === Consolidated Stock Alert Card ===
                  if (lowStockItems.isNotEmpty) ...[
                    _buildStockAlertCard(lowStockItems),
                    const SizedBox(height: 16),
                  ],

                  // === Grid 2 Kolom ===
                  if (gridItems.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            Icon(Icons.inventory_2_outlined, size: 48, color: Colors.grey[400]),
                            const SizedBox(height: 12),
                            Text(
                              'Belum ada data stok',
                              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.55,
                      ),
                      itemCount: gridItems.length,
                      itemBuilder: (context, index) {
                        return _buildStockCard(gridItems[index]);
                      },
                    ),

                  const SizedBox(height: 24),
                ],
              ),
            );
          },
          loading: () => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeSection(currentUser?.namaLengkap ?? 'Pekerja'),
                const SizedBox(height: 24),
                _buildStockHeader(),
                const SizedBox(height: 40),
                const Center(child: CircularProgressIndicator(color: AppColors.primary)),
              ],
            ),
          ),
          error: (error, stack) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeSection(currentUser?.namaLengkap ?? 'Pekerja'),
                const SizedBox(height: 24),
                _buildStockHeader(),
                const SizedBox(height: 40),
                Center(
                  child: Column(
                    children: [
                      Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                      const SizedBox(height: 12),
                      Text(
                        'Gagal memuat stok',
                        style: AppTextStyles.heading2.copyWith(color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tarik ke bawah untuk coba lagi',
                        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── AppBar ────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      surfaceTintColor: Colors.transparent,
      leading: GestureDetector(
        onTap: () {
          final currentUser = ref.read(currentUserProvider);
          _showProfileBottomSheet(context, ref, currentUser);
        },
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Image.asset(
            'assets/images/panda_mascot.png',
            fit: BoxFit.contain,
            errorBuilder:
                (_, __, ___) => const Icon(
                  Icons.pets,
                  color: AppColors.primary,
                  size: 28,
                ),
          ),
        ),
      ),
      title: Text(
        'Dashboard',
        style: AppTextStyles.heading1.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, size: 26),
          color: AppColors.textPrimary,
          onPressed: () {
            ref.read(showNotifikasiProvider.notifier).state = true;
          },
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  // ─── Greeting ──────────────────────────────────────────────────
  Widget _buildWelcomeSection(String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Selamat datang, $name',
          style: AppTextStyles.heading1.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Siap untuk shift hari ini?',
          style: AppTextStyles.bodyMedium.copyWith(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  // ─── Stock Header ───────────────────────────────────────────────
  Widget _buildStockHeader() {
    final timeFormat = DateFormat('HH:mm');
    final formattedTime = timeFormat.format(_lastUpdated);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Stok Bahan\nBaku',
          style: AppTextStyles.heading1.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
            height: 1.2,
          ),
        ),
        Row(
          children: [
            Text(
              'Terakhir diperbarui: $formattedTime WIB',
              style: AppTextStyles.bodyMedium.copyWith(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: _handleRefresh,
              child: Icon(
                Icons.refresh_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ─── Consolidated Stock Alert Card (Figma redesign) ──────────────
  Widget _buildStockAlertCard(List<Map<String, dynamic>> items) {
    // Pick icons for variety
    final icons = [
      Icons.inventory_2_rounded,
      Icons.restaurant_rounded,
      Icons.local_fire_department_rounded,
      Icons.egg_rounded,
      Icons.water_drop_rounded,
      Icons.fastfood_rounded,
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1E3E3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            'Stok Menipis',
            style: AppTextStyles.heading1.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF8B1A1A),
            ),
          ),
          const SizedBox(height: 8),
          // Warning icon + subtitle
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD4D4),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_rounded,
                  color: Color(0xFF8B1A1A),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Tindakan restock segera diperlukan.',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 15,
                    color: const Color(0xFF8B1A1A),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Pill badges wrapped
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final icon = icons[index % icons.length];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B1A1A),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      '${item['name']} (${item['current']} ${item['unit']})',
                      style: AppTextStyles.labelSemiBold.copyWith(
                        fontSize: 13,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ─── Stock Card (2-column grid) ─────────────────────────────────
  Widget _buildStockCard(Map<String, dynamic> item) {
    final status = item['status'] as String;
    final isKritis = status == 'kritis';
    final isMenipis = status == 'menipis';

    // Color scheme based on status
    Color bgColor = Colors.white;
    Color borderColor = const Color(0xFFF5F5F5);
    Color iconBg = const Color(0xFFFFF7F2);
    Color iconColor = AppColors.primary;
    Color quantityColor = AppColors.textPrimary;
    Color badgeBg = const Color(0xFFD1FAE5);
    Color badgeText = const Color(0xFF059669);
    String badgeLabel = 'Aman';

    if (isKritis) {
      bgColor = Colors.white;
      borderColor = const Color(0xFFF1E3E3);
      iconBg = const Color(0xFFFFE0E0);
      iconColor = const Color(0xFFEF4444);
      quantityColor = const Color(0xFFEF4444);
    } else if (isMenipis) {
      bgColor = const Color(0xFFFFF8F0);
      borderColor = const Color(0xFFFFE0B2);
      iconBg = const Color(0xFFFFF3E0);
      iconColor = const Color(0xFFF57C00);
      quantityColor = const Color(0xFFF57C00);
      badgeBg = const Color(0xFFFFF3E0);
      badgeText = const Color(0xFFF57C00);
      badgeLabel = 'Menipis';
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon + Badge row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.inventory_2_outlined,
                  color: iconColor,
                  size: 20,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isKritis ? const Color(0xFFFFCDD2) : badgeBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isKritis ? 'Kritis' : badgeLabel,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isKritis ? const Color(0xFFEF4444) : badgeText,
                  ),
                ),
              ),
            ],
          ),

          const Spacer(),

          // Quantity
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${item['current']}',
                style: AppTextStyles.heading1.copyWith(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: quantityColor,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  item['unit'] as String,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          // Name
          Text(
            item['name'] as String,
            style: AppTextStyles.labelSemiBold.copyWith(
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }


  // ─── Refresh ────────────────────────────────────────────────────
  Future<void> _handleRefresh() async {
    ref.invalidate(allStockItemsProvider);
    // Wait for the provider to finish loading
    await ref.read(allStockItemsProvider.future);
    if (mounted) {
      setState(() => _lastUpdated = DateTime.now());
    }
  }

  void _showProfileBottomSheet(BuildContext context, WidgetRef ref, dynamic currentUser) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFFF7F2),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                // Avatar
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 16),
                // Name
                Text(
                  currentUser?.namaLengkap ?? 'Budi',
                  style: AppTextStyles.heading1.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                // Role Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
                      ),
                      child: Text(
                        'PEKERJA',
                        style: AppTextStyles.labelSemiBold.copyWith(
                          fontSize: 10,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Dimsum Bakaran',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                // Menu Items
                _buildBottomSheetMenuItem(
                  icon: Icons.settings_outlined,
                  title: 'Pengaturan Profil',
                  onTap: () {
                    Navigator.pop(context); // Close bottom sheet
                    ref.read(showSettingsProvider.notifier).state = true;
                  },
                ),
                const SizedBox(height: 12),
                _buildBottomSheetMenuItem(
                  icon: Icons.history_outlined,
                  title: 'Riwayat Aktivitas',
                  onTap: () {
                    Navigator.pop(context);
                    // Navigate to Riwayat tab or specific screen
                  },
                ),
                const SizedBox(height: 24),
                // Logout Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _handleLogout(context, ref);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.logout, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Keluar Sesi',
                          style: AppTextStyles.buttonLarge.copyWith(fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomSheetMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F0),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.labelSemiBold.copyWith(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }

  void _handleLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Keluar Sesi', style: AppTextStyles.labelSemiBold),
            content: Text(
              'Apakah Anda yakin ingin keluar?',
              style: AppTextStyles.bodyMedium,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Batal', style: AppTextStyles.linkPrimary),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await ref.read(authProvider.notifier).logout();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Anda telah keluar')),
                    );
                    context.go(RouteConstants.login);
                  }
                },
                child: Text(
                  'Keluar',
                  style: AppTextStyles.linkPrimary.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
    );
  }
}
