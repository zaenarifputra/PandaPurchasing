import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/dialog_utils.dart';
import '../../../../models/transaction_model.dart';
import '../../../../providers/repository_providers.dart';
import '../../../../providers/transaction_provider.dart';

class TransactionDetailModal extends ConsumerWidget {
  final Transaction transaction;

  const TransactionDetailModal({super.key, required this.transaction});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.r),
              topRight: Radius.circular(20.r),
            ),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: EdgeInsets.only(top: 12.h),
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 20.w, 20.w, 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Detail Transaksi ${transaction.transactionNumber}',
                              style: GoogleFonts.lexend(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(context),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),

                      SizedBox(height: 16.h),

                      // Transaction Info
                      Wrap(
                        spacing: 16.w,
                        runSpacing: 8.h,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 16.sp,
                                color: Colors.grey[600],
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                '${DateFormat('dd MMM, HH:mm', 'id_ID').format(transaction.transactionDate)} WIB',
                                style: GoogleFonts.lexend(
                                  fontSize: 13.sp,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.person_outline,
                                size: 16.sp,
                                color: Colors.grey[600],
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                'oleh: ${transaction.cashierName}',
                                style: GoogleFonts.lexend(
                                  fontSize: 13.sp,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      SizedBox(height: 12.h),

                      // Payment Method
                      Row(
                        children: [
                          Icon(
                            Icons.payment,
                            size: 16.sp,
                            color: Colors.grey[600],
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'Metode: ${transaction.paymentMethod == PaymentMethod.tunai ? 'Tunai' : 'QRIS'}',
                            style: GoogleFonts.lexend(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20.h),

                      // Items List
                      Text(
                        'DAFTAR PESANAN',
                        style: GoogleFonts.lexend(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                          letterSpacing: 0.5,
                        ),
                      ),

                      SizedBox(height: 12.h),

                      ...transaction.items.map(
                        (item) => Container(
                          margin: EdgeInsets.only(bottom: 12.h),
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFCE4EC),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 32.w,
                                height: 32.w,
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFB71C1C,
                                  ).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                child: Center(
                                  child: Text(
                                    'x${item.quantity}',
                                    style: GoogleFonts.lexend(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFFB71C1C),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.productName + (item.catatan != null ? ' (${item.catatan})' : ''),
                                      style: GoogleFonts.lexend(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                    if (item.selectedBahan.isNotEmpty)
                                      Padding(
                                        padding: EdgeInsets.only(top: 2.h),
                                        child: Text(
                                          'Bahan: ${_formatSelectedBahan(item.selectedBahan)}',
                                          style: GoogleFonts.lexend(
                                            fontSize: 11.sp,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ),
                                    Text(
                                      'Rp ${NumberFormat('#,###', 'id_ID').format(item.pricePerItem)} / item',
                                      style: GoogleFonts.lexend(
                                        fontSize: 11.sp,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 8.w),
                              ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: 104.w),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    'Rp ${NumberFormat('#,###', 'id_ID').format(item.totalPrice)}',
                                    style: GoogleFonts.lexend(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 16.h),

                      // Total
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFCE4EC),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Total Tagihan',
                                style: GoogleFonts.lexend(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: 160.w),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'Rp ${NumberFormat('#,###', 'id_ID').format(transaction.totalAmount)}',
                                  style: GoogleFonts.lexend(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFB71C1C),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 20.h),

                      // Delete Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            _showDeleteConfirmation(context, ref);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFB71C1C),
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.delete_outline,
                                color: Colors.white,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                'Hapus Transaksi',
                                style: GoogleFonts.lexend(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(
              'Hapus Transaksi?',
              style: GoogleFonts.lexend(fontWeight: FontWeight.w600),
            ),
            content: Text(
              'Apakah Anda yakin ingin menghapus transaksi ${transaction.transactionNumber}? Stok akan dikembalikan.',
              style: GoogleFonts.lexend(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(
                  'Batal',
                  style: GoogleFonts.lexend(color: Colors.grey[600]),
                ),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(dialogContext); // Close dialog

                  // Show loading
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder:
                        (_) => Center(
                          child: Container(
                            padding: EdgeInsets.all(24.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CircularProgressIndicator(
                                  color: Color(0xFFB71C1C),
                                ),
                                SizedBox(height: 16.h),
                                Text(
                                  'Menghapus transaksi...',
                                  style: GoogleFonts.lexend(fontSize: 14.sp),
                                ),
                              ],
                            ),
                          ),
                        ),
                  );

                  try {
                    final repository = ref.read(transactionRepositoryProvider);
                    await repository.cancelTransaction(
                      transaction.id,
                      'Dihapus oleh owner',
                    );

                    // Invalidate all transaction providers
                    ref.invalidate(allTransactionsProvider);
                    ref.invalidate(filteredTransactionsProvider);
                    ref.invalidate(todayRevenueProvider);
                    ref.invalidate(thisMonthRevenueProvider);
                    ref.invalidate(thisYearRevenueProvider);
                    ref.invalidate(todayTransactionCountProvider);

                    if (context.mounted) {
                      Navigator.pop(context); // Close loading
                      Navigator.pop(context); // Close modal
                      await AppDialogs.showStatusDialog(
                        context,
                        isSuccess: true,
                        title: 'Berhasil',
                        message:
                            'Transaksi ${transaction.transactionNumber} berhasil dihapus.',
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      Navigator.pop(context); // Close loading
                      await AppDialogs.showStatusDialog(
                        context,
                        isSuccess: false,
                        title: 'Gagal Menghapus',
                        message: 'Gagal menghapus: ${e.toString()}',
                      );
                    }
                  }
                },
                child: Text(
                  'Hapus',
                  style: GoogleFonts.lexend(
                    color: const Color(0xFFB71C1C),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  String _formatSelectedBahan(List<String> bahan) {
    final counts = <String, int>{};
    for (final item in bahan) {
      counts[item] = (counts[item] ?? 0) + 1;
    }
    return counts.entries
        .map(
          (entry) =>
              entry.value > 1 ? '${entry.key} x${entry.value}' : entry.key,
        )
        .join(', ');
  }
}
