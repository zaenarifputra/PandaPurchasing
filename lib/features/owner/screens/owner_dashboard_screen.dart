import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/route_constants.dart';
import '../../../core/constants/storage_keys.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/auth_state_model.dart';
import '../../../models/stock_model.dart';
import '../../../providers/stock_provider.dart';
import '../../../providers/transaction_provider.dart';
import '../../../data/services/storage_service.dart';
import '../widgets/owner_bottom_nav.dart';
import '../widgets/owner_app_bar.dart';
import '../dashboard/screens/all_stock_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

/// Owner Dashboard Screen
///
/// Dashboard khusus untuk Owner dengan design sesuai mockup.
/// Menampilkan:
/// - Stok kritis
/// - Pendapatan hari ini
/// - Total transaksi
/// - Produk terlaris
/// - Kondisi stok
class OwnerDashboardScreen extends ConsumerStatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  ConsumerState<OwnerDashboardScreen> createState() =>
      _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends ConsumerState<OwnerDashboardScreen> {
  final _storageService = StorageService();
  RealtimeChannel? _dashboardChannel;
  Timer? _midnightRefreshTimer;
  DateTime _dashboardDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Show welcome notification after build - only once per login session
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showWelcomeNotificationOnce();
    });
    _scheduleMidnightRefresh();

    // Listen to realtime changes for dashboard
    _dashboardChannel = Supabase.instance.client
        .channel('public:dashboard_screen')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'transaksi',
          callback: (payload) {
            if (mounted) {
              ref.invalidate(todayRevenueProvider);
              ref.invalidate(yesterdayRevenueProvider);
              ref.invalidate(thisMonthRevenueProvider);
              ref.invalidate(thisYearRevenueProvider);
              ref.invalidate(todayTransactionCountProvider);
              ref.invalidate(topSellingProductTodayProvider);
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'stok_bahan',
          callback: (payload) {
            if (mounted) {
              ref.invalidate(criticalStockItemsProvider);
              ref.invalidate(allStockItemsProvider);
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'restock_log',
          callback: (payload) {
            if (mounted) {
              ref.invalidate(criticalStockItemsProvider);
              ref.invalidate(allStockItemsProvider);
            }
          },
        );
    _dashboardChannel?.subscribe();
  }

  @override
  void dispose() {
    _midnightRefreshTimer?.cancel();
    _dashboardChannel?.unsubscribe();
    super.dispose();
  }

  void _scheduleMidnightRefresh() {
    _midnightRefreshTimer?.cancel();

    final now = DateTime.now();
    final nextDay = DateTime(now.year, now.month, now.day + 1);
    final delay = nextDay.difference(now) + const Duration(seconds: 2);

    _midnightRefreshTimer = Timer(delay, () {
      if (!mounted) return;
      setState(() => _dashboardDay = DateTime.now());
      _invalidateDailyMetrics();
      _scheduleMidnightRefresh();
    });
  }

  void _invalidateDailyMetrics() {
    ref.invalidate(todayRevenueProvider);
    ref.invalidate(yesterdayRevenueProvider);
    ref.invalidate(thisMonthRevenueProvider);
    ref.invalidate(thisYearRevenueProvider);
    ref.invalidate(todayTransactionCountProvider);
    ref.invalidate(topSellingProductTodayProvider);
  }

  Future<void> _showWelcomeNotificationOnce() async {
    // Check if welcome notification has been shown in this session
    final hasShown =
        await _storageService.getBool(StorageKeys.hasShownWelcome) ?? false;

    if (!hasShown) {
      final currentUser = ref.read(currentUserProvider);
      if (currentUser != null && mounted) {
        // Mark as shown
        await _storageService.setBool(StorageKeys.hasShownWelcome, true);

        // Show the notification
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
  }

  @override
  Widget build(BuildContext context) {
    // Listen to auth state changes for logout
    ref.listen<AuthState>(authProvider, (previous, next) {
      next.maybeWhen(
        unauthenticated: () {
          // Navigate to login when logged out
          context.go(RouteConstants.login);
        },
        orElse: () {},
      );
    });

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      appBar: const OwnerAppBar(title: 'Dashboard'),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() => _dashboardDay = DateTime.now());
          _invalidateDailyMetrics();
          ref.invalidate(criticalStockItemsProvider);
          ref.invalidate(allStockItemsProvider);

          try {
            await Future.wait([
              ref.read(todayRevenueProvider.future),
              ref.read(yesterdayRevenueProvider.future),
              ref.read(thisMonthRevenueProvider.future),
              ref.read(thisYearRevenueProvider.future),
              ref.read(todayTransactionCountProvider.future),
              ref.read(topSellingProductTodayProvider.future),
              ref.read(criticalStockItemsProvider.future),
              ref.read(allStockItemsProvider.future),
            ]);
          } catch (_) {}
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting with user name
              Builder(
                builder: (context) {
                  final user = ref.watch(currentUserProvider);
                  final greeting = _getGreeting();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$greeting,',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontSize: 14,
                          color: const Color(0xFF8A777B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.namaLengkap ?? 'Owner',
                        style: AppTextStyles.heading1.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF24191C),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 6),
              // Date row
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: Colors.red[400],
                    ),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat(
                        'EEEE, dd MMMM yyyy',
                        'id_ID',
                      ).format(_dashboardDay),
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6B5559),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              _buildStokKritisAlert(context),

              const SizedBox(height: 20),

              _buildPendapatanCard(),

              const SizedBox(height: 14),

              SizedBox(
                height: 170,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _buildTotalTransaksiCard()),
                    const SizedBox(width: 14),
                    Expanded(child: _buildProdukTerlarisCard()),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              _buildKondisiStokSection(context),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const OwnerBottomNav(currentIndex: 0),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  Widget _buildStokKritisAlert(BuildContext context) {
    final criticalStocksAsync = ref.watch(criticalStockItemsProvider);

    return criticalStocksAsync.when(
      data: (stocks) {
        if (stocks.isEmpty) {
          return const SizedBox.shrink();
        }

        final names = stocks
            .map(
              (s) => '${s.name} (${s.currentQuantity} ${s.unit.displayName})',
            )
            .join(', ');

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFF0F0), Color(0xFFFFE4E8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFFCDD2).withValues(alpha: 0.6)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFB71C1C).withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.red[200]!),
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: 20,
                  color: Colors.red[600],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stok Kritis: ${stocks.length} Bahan',
                      style: AppTextStyles.labelSemiBold.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF24191C),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      names,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: const Color(0xFF7B5A60),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AllStockScreen(),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFFCDD2)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withValues(alpha: 0.06),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    'Lihat Detail',
                    style: AppTextStyles.labelSemiBold.copyWith(
                      color: Colors.red[700],
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (e, st) =>
              Text('Error: $e', style: const TextStyle(color: Colors.red)),
    );
  }

  BoxDecoration _dashboardCardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFF1E3E3).withValues(alpha: 0.7)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.03),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _metricIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: Colors.red[700], size: 20),
    );
  }

  Widget _buildPendapatanCard() {
    return GestureDetector(
      onTap: () => _showRevenueTrackingDialog(context),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: _dashboardCardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _metricIcon(Icons.payments_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Pendapatan Hari Ini',
                    style: AppTextStyles.labelSemiBold.copyWith(
                      color: const Color(0xFF6B5559),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.grey[400],
                  size: 14,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ref
                      .watch(todayRevenueProvider)
                      .when(
                        data:
                            (revenue) => FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Rp ${NumberFormat('#,###', 'id_ID').format(revenue)}',
                                style: AppTextStyles.heading1.copyWith(
                                  color: Colors.red[700],
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                        loading:
                            () => const SizedBox(
                              height: 28,
                              width: 28,
                              child: CircularProgressIndicator(),
                            ),
                        error:
                            (e, st) => Text(
                              '-',
                              style: AppTextStyles.heading1.copyWith(
                                color: Colors.red[700],
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                      ),
                ),
                const SizedBox(width: 12),
                _buildPercentageBadge(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showRevenueTrackingDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tracking Omset',
                    style: AppTextStyles.heading2.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF24191C),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: Colors.grey[600]),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Laporan ringkas omset restoran secara real-time.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.grey[600],
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),
              _buildRevenueRow('Hari Ini', todayRevenueProvider),
              const SizedBox(height: 12),
              _buildRevenueRow('Bulan Ini', thisMonthRevenueProvider),
              const SizedBox(height: 12),
              _buildRevenueRow('Tahun Ini', thisYearRevenueProvider),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRevenueRow(
    String title,
    ProviderListenable<AsyncValue<int>> provider,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFE8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTextStyles.labelSemiBold.copyWith(
              color: const Color(0xFF6B5559),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          ref
              .watch(provider)
              .when(
                data:
                    (revenue) => Text(
                      'Rp ${NumberFormat('#,###', 'id_ID').format(revenue)}',
                      style: AppTextStyles.heading1.copyWith(
                        color: Colors.red[700],
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                loading:
                    () => const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                error:
                    (e, st) => Text(
                      '-',
                      style: AppTextStyles.heading1.copyWith(
                        color: Colors.red[700],
                        fontSize: 16,
                      ),
                    ),
              ),
        ],
      ),
    );
  }

  Widget _buildPercentageBadge() {
    final todayAsync = ref.watch(todayRevenueProvider);
    final yesterdayAsync = ref.watch(yesterdayRevenueProvider);

    return todayAsync.when(
      data:
          (todayRevenue) => yesterdayAsync.when(
            data: (yesterdayRevenue) {
              if (yesterdayRevenue == 0 && todayRevenue == 0) {
                return const SizedBox.shrink();
              }

              double percentage;
              if (yesterdayRevenue == 0) {
                percentage = 100;
              } else {
                percentage =
                    ((todayRevenue - yesterdayRevenue) / yesterdayRevenue) *
                    100;
              }

              final isPositive = percentage >= 0;
              final color = isPositive ? Colors.green : Colors.red;
              final icon =
                  isPositive ? Icons.arrow_upward : Icons.arrow_downward;

              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color[50],
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: color[700], size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${percentage.abs().toStringAsFixed(1)}%',
                      style: AppTextStyles.labelSemiBold.copyWith(
                        color: color[700],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildTotalTransaksiCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _dashboardCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _metricIcon(Icons.receipt_long_outlined),
          const SizedBox(height: 12),
          Text(
            'Total Transaksi',
            style: AppTextStyles.labelSemiBold.copyWith(
              color: const Color(0xFF6B5559),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          ref
              .watch(todayTransactionCountProvider)
              .when(
                data:
                    (count) => Text(
                      count.toString(),
                      style: AppTextStyles.heading1.copyWith(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF24191C),
                      ),
                    ),
                loading:
                    () => const SizedBox(
                      height: 32,
                      width: 32,
                      child: CircularProgressIndicator(),
                    ),
                error:
                    (e, st) => Text(
                      '-',
                      style: AppTextStyles.heading1.copyWith(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
              ),
        ],
      ),
    );
  }

  Widget _buildProdukTerlarisCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _dashboardCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _metricIcon(Icons.star_border_rounded),
          const SizedBox(height: 12),
          Text(
            'Produk Terlaris',
            style: AppTextStyles.labelSemiBold.copyWith(
              color: const Color(0xFF6B5559),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          ref
              .watch(topSellingProductTodayProvider)
              .when(
                data:
                    (productName) => Text(
                      productName ?? 'Belum ada',
                      style: AppTextStyles.labelSemiBold.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF24191C),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                loading:
                    () => const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(),
                    ),
                error:
                    (e, st) => Text(
                      '-',
                      style: AppTextStyles.labelSemiBold.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
              ),
        ],
      ),
    );
  }

  Widget _buildKondisiStokSection(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Kondisi Stok',
              style: AppTextStyles.heading2.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AllStockScreen(),
                  ),
                );
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Row(
                children: [
                  Text(
                    'Lihat Semua',
                    style: AppTextStyles.labelSemiBold.copyWith(
                      color: Colors.red[700],
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward, color: Colors.red[700], size: 16),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ref
            .watch(allStockItemsProvider)
            .when(
              data: (stocks) {
                if (stocks.isEmpty) {
                  return _buildStockConditionMessageCard(
                    icon: Icons.inventory_2_outlined,
                    title: 'Belum ada data stok',
                    message: 'Tambahkan bahan agar kondisi stok bisa dipantau.',
                    color: Colors.grey[700]!,
                  );
                }

                final safeCount = stocks.where((stock) => stock.isSafe).length;
                final lowCount = stocks.where((stock) => stock.isLow).length;
                final criticalCount =
                    stocks.where((stock) => stock.isCritical).length;

                return _buildStockConditionSummary(
                  totalCount: stocks.length,
                  safeCount: safeCount,
                  lowCount: lowCount,
                  criticalCount: criticalCount,
                );
              },
              loading:
                  () => _buildStockConditionMessageCard(
                    icon: Icons.hourglass_top_rounded,
                    title: 'Memuat kondisi stok',
                    message: 'Mengambil data stok terbaru.',
                    color: Colors.red[700]!,
                    showLoader: true,
                  ),
              error:
                  (e, st) => _buildStockConditionMessageCard(
                    icon: Icons.error_outline_rounded,
                    title: 'Stok belum terbaca',
                    message: 'Tarik ulang halaman untuk mengambil data stok.',
                    color: Colors.red[700]!,
                  ),
            ),
      ],
    );
  }

  Widget _buildStockConditionMessageCard({
    required IconData icon,
    required String title,
    required String message,
    required Color color,
    bool showLoader = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _dashboardCardDecoration(),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child:
                showLoader
                    ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: color,
                      ),
                    )
                    : Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.labelSemiBold.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF3A2A2D),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 12,
                    color: const Color(0xFF8A777B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockConditionSummary({
    required int totalCount,
    required int safeCount,
    required int lowCount,
    required int criticalCount,
  }) {
    final alertText =
        criticalCount > 0
            ? '$criticalCount bahan sekarat perlu restock segera'
            : lowCount > 0
            ? '$lowCount bahan menipis perlu dipantau'
            : 'Semua stok berada dalam kondisi aman';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _dashboardCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Icon + Title
          Row(
            children: [
              _metricIcon(Icons.inventory_2_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status Persediaan',
                      style: AppTextStyles.labelSemiBold.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF24191C),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$totalCount bahan terpantau',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: const Color(0xFF8A777B),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // AMAN row
          _buildStockStatusRow(
            label: 'AMAN',
            subtitle: 'Persediaan cukup',
            count: safeCount,
            icon: Icons.check_circle_outline,
            accentColor: Colors.green[700]!,
            backgroundColor: const Color(0xFFF1F9F1),
          ),
          const SizedBox(height: 10),

          // MENIPIS row
          _buildStockStatusRow(
            label: 'MENIPIS',
            subtitle: 'Hampir habis',
            count: lowCount,
            icon: Icons.warning_amber_rounded,
            accentColor: Colors.orange[700]!,
            backgroundColor: const Color(0xFFFFF8F0),
          ),
          const SizedBox(height: 10),

          // SEKARAT row
          _buildStockStatusRow(
            label: 'SEKARAT',
            subtitle: 'Butuh restock segera',
            count: criticalCount,
            icon: Icons.error_outline_rounded,
            accentColor: Colors.red[600]!,
            backgroundColor: const Color(0xFFFFF0F0),
          ),
          const SizedBox(height: 14),

          // Bottom alert bar
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AllStockScreen(),
                ),
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.red[700]!, Colors.red[800]!],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_rounded,
                    color: Colors.white.withValues(alpha: 0.9),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      alertText,
                      style: AppTextStyles.labelSemiBold.copyWith(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: Colors.white.withValues(alpha: 0.7),
                    size: 14,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockStatusRow({
    required String label,
    required String subtitle,
    required int count,
    required IconData icon,
    required Color accentColor,
    required Color backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Icon(icon, color: accentColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.labelSemiBold.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 12,
                    color: const Color(0xFF6B5559),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$count',
            style: AppTextStyles.heading1.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: false,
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
                  // Title
                  Text(
                    'Logout',
                    style: AppTextStyles.heading2.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Content
                  Text(
                    'Apakah Anda yakin ingin keluar?',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.grey[700],
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: BorderSide(color: Colors.grey[300]!),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Batal',
                            style: AppTextStyles.labelSemiBold.copyWith(
                              color: Colors.grey[700],
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            ref.read(authProvider.notifier).logout();
                          },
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
                            'Logout',
                            style: AppTextStyles.labelSemiBold.copyWith(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
  }
}
