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

  @override
  void initState() {
    super.initState();
    // Show welcome notification after build - only once per login session
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showWelcomeNotificationOnce();
    });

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
    _dashboardChannel?.unsubscribe();
    super.dispose();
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
          ref.invalidate(todayRevenueProvider);
          ref.invalidate(yesterdayRevenueProvider);
          ref.invalidate(todayTransactionCountProvider);
          ref.invalidate(topSellingProductTodayProvider);
          ref.invalidate(criticalStockItemsProvider);
          ref.invalidate(allStockItemsProvider);

          try {
            await Future.wait([
              ref.read(todayRevenueProvider.future),
              ref.read(yesterdayRevenueProvider.future),
              ref.read(todayTransactionCountProvider.future),
              ref.read(topSellingProductTodayProvider.future),
              ref.read(criticalStockItemsProvider.future),
              ref.read(allStockItemsProvider.future),
            ]);
          } catch (_) {}
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dashboard',
                style: AppTextStyles.heading1.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF24191C),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 20,
                    color: Colors.brown[300],
                  ),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat(
                      'EEEE, dd MMMM yyyy',
                      'id_ID',
                    ).format(DateTime.now()),
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF5B444A),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              _buildStokKritisAlert(context),

              const SizedBox(height: 24),

              _buildPendapatanCard(),

              const SizedBox(height: 16),

              SizedBox(
                height: 170,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _buildTotalTransaksiCard()),
                    const SizedBox(width: 16),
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
            color: const Color(0xFFFFE8F0),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFB71C1C).withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 24,
                color: Colors.red[100],
              ),
              const SizedBox(width: 14),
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
                    const SizedBox(height: 8),
                    Text(
                      names,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: const Color(0xFF684D54),
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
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
                  backgroundColor: Colors.white.withValues(alpha: 0.55),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Lihat Detail',
                  style: AppTextStyles.labelSemiBold.copyWith(
                    color: Colors.red[700],
                    fontSize: 13,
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
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFFF1E3E3)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  Widget _metricIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEDF2),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(icon, color: Colors.red[700], size: 22),
    );
  }

  Widget _buildPendapatanCard() {
    return Container(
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
                  return const Center(child: Text('Belum ada data stok'));
                }

                // Prioritize critical and low stocks, then normal
                final sortedStocks = List<StockItem>.from(stocks);
                sortedStocks.sort((a, b) {
                  if (a.isCritical && !b.isCritical) return -1;
                  if (!a.isCritical && b.isCritical) return 1;
                  if (a.isLow && !b.isLow) return -1;
                  if (!a.isLow && b.isLow) return 1;
                  return 0;
                });

                final displayStocks = sortedStocks.take(3).toList();

                return Column(
                  children:
                      displayStocks.map((stock) {
                        String subtitle =
                            'Aman (${stock.currentQuantity} ${stock.unit.displayName})';
                        Color subtitleColor = Colors.green[700]!;

                        if (stock.isCritical) {
                          subtitle =
                              'Kritis (${stock.currentQuantity} ${stock.unit.displayName})';
                          subtitleColor = Colors.red[700]!;
                        } else if (stock.isLow) {
                          subtitle =
                              'Menipis (${stock.currentQuantity} ${stock.unit.displayName})';
                          subtitleColor = Colors.orange[700]!;
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildStokItem(
                            icon: Icons.inventory_2,
                            title: stock.name,
                            subtitle: subtitle,
                            subtitleColor: subtitleColor,
                            iconColor: Colors.red[700]!,
                          ),
                        );
                      }).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error:
                  (e, st) => Text(
                    'Error: $e',
                    style: const TextStyle(color: Colors.red),
                  ),
            ),
      ],
    );
  }

  Widget _buildStokItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color subtitleColor,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _dashboardCardDecoration(),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEDF2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.labelSemiBold.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: subtitleColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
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
