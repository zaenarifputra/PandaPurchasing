import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../models/transaction_model.dart';

class TransactionCard extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback onTap;

  const TransactionCard({
    super.key,
    required this.transaction,
    required this.onTap,
  });

  String _getItemsSummary() {
    return transaction.items
        .map((item) {
          return '${item.productName} x${item.quantity}';
        })
        .join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final bool isCancelled = transaction.status == TransactionStatus.dibatalkan;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: isCancelled ? const Color(0xFFFCE4EC) : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      transaction.transactionNumber,
                      style: GoogleFonts.lexend(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      DateFormat('HH:mm').format(transaction.transactionDate) +
                          ' WIB',
                      style: GoogleFonts.lexend(
                        fontSize: 12.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                Icon(
                  Icons.receipt_outlined,
                  size: 20.sp,
                  color: Colors.grey[400],
                ),
              ],
            ),

            SizedBox(height: 8.h),

            // Cashier
            Text(
              'oleh: ${transaction.cashierName}',
              style: GoogleFonts.lexend(
                fontSize: 11.sp,
                color: Colors.grey[600],
              ),
            ),

            SizedBox(height: 8.h),

            // Items Summary
            Text(
              _getItemsSummary(),
              style: GoogleFonts.lexend(fontSize: 13.sp, color: Colors.black87),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            SizedBox(height: 12.h),

            // Footer
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rp ${NumberFormat('#,###', 'id_ID').format(transaction.totalAmount)}',
                      style: GoogleFonts.lexend(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      transaction.paymentMethod == PaymentMethod.tunai
                          ? 'RP Tunai'
                          : 'RP QRIS',
                      style: GoogleFonts.lexend(
                        fontSize: 11.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color:
                        isCancelled
                            ? Colors.grey[300]
                            : const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    isCancelled ? 'DIBATALKAN' : 'AKTIF',
                    style: GoogleFonts.lexend(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color:
                          isCancelled
                              ? Colors.grey[700]
                              : const Color(0xFF2E7D32),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
