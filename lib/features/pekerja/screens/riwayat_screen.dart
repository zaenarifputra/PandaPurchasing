import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/transaction_provider.dart' as global;
import '../providers/transaction_provider.dart';
import '../widgets/transaction_card.dart';
import '../widgets/filter_chip_row.dart';
import '../widgets/profile_bottom_sheet.dart';
import '../providers/ui_provider.dart';

/// Halaman Riwayat Transaksi.
/// Menampilkan daftar transaksi hari ini dengan filter metode pembayaran.
class RiwayatScreen extends ConsumerWidget {
  const RiwayatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(filteredTransactionsProvider);
    final selectedFilter = ref.watch(transactionFilterProvider);
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(now);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: GestureDetector(
          onTap: () {
            showPekerjaProfileBottomSheet(context, ref, null);
          },
          child: Padding(
            padding: const EdgeInsets.all(10),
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
          'Riwayat Transaksi',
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
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // Title
            Text(
              'Riwayat Transaksi Hari Ini',
              style: AppTextStyles.heading1.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  dateStr,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Filter chips
            FilterChipRow(
              filters: const ['Semua', 'Tunai', 'QRIS'],
              selected: selectedFilter,
              onSelected:
                  (val) =>
                      ref.read(transactionFilterProvider.notifier).state = val,
            ),

            const SizedBox(height: 16),

            // Transaction list
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async {
                  ref.invalidate(global.allTransactionsProvider);
                  // Wait for data to reload
                  await ref.read(global.allTransactionsProvider.future);
                },
                child: transactionsAsync.when(
                  data:
                      (transactions) =>
                          transactions.isEmpty
                              ? ListView(
                                children: [
                                  SizedBox(
                                    height: MediaQuery.of(context).size.height * 0.4,
                                    child: Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.receipt_long_outlined,
                                            size: 48,
                                            color: AppColors.textSecondary.withValues(
                                              alpha: 0.3,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            'Belum ada transaksi',
                                            style: AppTextStyles.bodyMedium.copyWith(
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Tarik ke bawah untuk refresh',
                                            style: AppTextStyles.bodyMedium.copyWith(
                                              fontSize: 12,
                                              color: AppColors.textSecondary.withValues(alpha: 0.5),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              )
                              : ListView.builder(
                                itemCount: transactions.length,
                                itemBuilder: (context, index) {
                                  return TransactionCard(
                                    transaction: transactions[index],
                                  );
                                },
                              ),
                  loading:
                      () => const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                  error:
                      (error, stack) => ListView(
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.4,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.error_outline,
                                    color: AppColors.error,
                                    size: 48,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Gagal memuat transaksi',
                                    style: AppTextStyles.heading2.copyWith(
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    error.toString(),
                                    style: AppTextStyles.bodyRegular.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
