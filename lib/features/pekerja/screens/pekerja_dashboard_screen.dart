import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/route_constants.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/auth_state_model.dart';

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
  int _selectedIndex = 0;
  DateTime _lastUpdated = DateTime.now();

  // Data stok dummy sesuai Figma
  final List<Map<String, dynamic>> _stockItems = [
    {'name': 'Nori', 'current': 20, 'status': 'kritis', 'unit': 'pcs'},
    {
      'name': 'Ayam Original',
      'current': 45,
      'status': 'aman',
      'unit': 'pcs',
    },
    {'name': 'Ayam Udang', 'current': 30, 'status': 'aman', 'unit': 'pcs'},
    {'name': 'Smokebeef', 'current': 25, 'status': 'aman', 'unit': 'pcs'},
    {'name': 'Keju', 'current': 20, 'status': 'aman', 'unit': 'pcs'},
    {
      'name': 'Lumpia Kulit Tahu',
      'current': 40,
      'status': 'aman',
      'unit': 'pcs',
      'subtitle': 'Stok harian cukup',
      'isWide': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);

    ref.listen<AuthState>(authProvider, (previous, next) {
      next.maybeWhen(
        unauthenticated: () {
          context.go(RouteConstants.login);
        },
        orElse: () {},
      );
    });

    // Items kritis untuk banner
    final kritisItems =
        _stockItems.where((item) => item['status'] == 'kritis').toList();
    // Items grid (non-wide, non-kritis + kritis)
    final gridItems =
        _stockItems.where((item) => item['isWide'] != true).toList();
    // Items full-width
    final wideItems =
        _stockItems.where((item) => item['isWide'] == true).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _handleRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // === Greeting Section ===
              _buildWelcomeSection(
                currentUser?.namaLengkap ?? 'Budi',
              ),

              const SizedBox(height: 24),

              // === Stok Bahan Baku Header ===
              _buildStockHeader(),

              const SizedBox(height: 16),

              // === Alert Banner (Kritis Items) ===
              if (kritisItems.isNotEmpty) ...[
                ...kritisItems
                    .map((item) => _buildAlertBanner(item))
                    .toList(),
                const SizedBox(height: 16),
              ],

              // === Grid 2 Kolom ===
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.05,
                ),
                itemCount: gridItems.length,
                itemBuilder: (context, index) {
                  return _buildStockCard(gridItems[index]);
                },
              ),

              // === Full Width Cards ===
              if (wideItems.isNotEmpty) ...[
                const SizedBox(height: 12),
                ...wideItems.map((item) => _buildWideStockCard(item)).toList(),
              ],

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  // ─── AppBar ────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      surfaceTintColor: Colors.transparent,
      leading: Padding(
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
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Notifikasi - Coming Soon')),
            );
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

  // ─── Alert Banner (Figma style) ─────────────────────────────────
  Widget _buildAlertBanner(Map<String, dynamic> item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFFFCDD2),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          // Warning icon
          const Icon(
            Icons.warning_amber_rounded,
            color: Color(0xFFEF4444),
            size: 20,
          ),
          const SizedBox(width: 10),
          // Name & subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'] as String,
                  style: AppTextStyles.labelSemiBold.copyWith(
                    fontSize: 14,
                    color: const Color(0xFFEF4444),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Stok Kritis! Segera restock.',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 12,
                    color: const Color(0xFFEF4444),
                  ),
                ),
              ],
            ),
          ),
          // Quantity
          Text(
            '${item['current']}',
            style: AppTextStyles.heading1.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFEF4444),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            item['unit'] as String,
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: 12,
              color: const Color(0xFFEF4444),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Stock Card (2-column grid) ─────────────────────────────────
  Widget _buildStockCard(Map<String, dynamic> item) {
    final isKritis = item['status'] == 'kritis';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isKritis ? const Color(0xFFFFF0F0) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isKritis
              ? const Color(0xFFFFCDD2)
              : const Color(0xFFF5F5F5),
          width: 1,
        ),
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
                  color: isKritis
                      ? const Color(0xFFFFE0E0)
                      : const Color(0xFFFFF7F2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.inventory_2_outlined,
                  color: isKritis
                      ? const Color(0xFFEF4444)
                      : AppColors.primary,
                  size: 20,
                ),
              ),
              if (!isKritis)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1FAE5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Aman',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF059669),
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
                  color: isKritis
                      ? const Color(0xFFEF4444)
                      : AppColors.textPrimary,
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

  // ─── Wide Card (full-width, horizontal layout) ──────────────────
  Widget _buildWideStockCard(Map<String, dynamic> item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF5F5F5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7F2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          // Name & subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'] as String,
                  style: AppTextStyles.labelSemiBold.copyWith(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (item['subtitle'] != null)
                  Text(
                    item['subtitle'] as String,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          // Quantity
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${item['current']}',
                style: AppTextStyles.heading1.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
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
        ],
      ),
    );
  }

  // ─── Bottom Nav ─────────────────────────────────────────────────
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
                label: 'Transaksi',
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
    final isSelected = _selectedIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _selectedIndex = index);
          if (index != 0) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('$label - Coming Soon')),
            );
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                color:
                    isSelected ? AppColors.primary : AppColors.textSecondary,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontSize: 11,
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.w400,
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

  // ─── Refresh ────────────────────────────────────────────────────
  Future<void> _handleRefresh() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      setState(() => _lastUpdated = DateTime.now());
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data stok berhasil diperbarui'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}
