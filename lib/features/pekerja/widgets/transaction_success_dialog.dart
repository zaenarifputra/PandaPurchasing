import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Dialog popup untuk konfirmasi transaksi berhasil.
/// Muncul di tengah layar, bukan halaman baru.
class TransactionSuccessDialog extends StatelessWidget {
  final int totalAmount;
  final String paymentMethod;

  const TransactionSuccessDialog({
    super.key,
    required this.totalAmount,
    required this.paymentMethod,
  });

  /// Helper function untuk menampilkan dialog dari mana saja.
  static Future<void> show(
    BuildContext context, {
    required int totalAmount,
    required String paymentMethod,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => TransactionSuccessDialog(
        totalAmount: totalAmount,
        paymentMethod: paymentMethod,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr = DateFormat('d MMM yyyy', 'id_ID').format(now);
    final txId = '#${now.millisecondsSinceEpoch.toString().substring(7)}';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 80),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Success icon
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFD1FAE5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 36,
                color: Color(0xFF059669),
              ),
            ),

            const SizedBox(height: 18),

            Text(
              'Transaksi Berhasil!',
              style: AppTextStyles.heading1.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Pembayaran telah diterima.',
              style: AppTextStyles.bodyMedium.copyWith(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 20),

            // Detail
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF0F0F0)),
              ),
              child: Column(
                children: [
                  _row('Total Pembayaran',
                      'Rp ${_formatPrice(totalAmount)}', true),
                  const SizedBox(height: 10),
                  _row('ID Transaksi', txId, false),
                  const SizedBox(height: 10),
                  _row('Metode', paymentMethod, false),
                  const SizedBox(height: 10),
                  _row('Tanggal', dateStr, false),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Tombol kembali
            SizedBox(
              width: double.infinity,
              child: Material(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Center(
                      child: Text(
                        'Kembali ke Kasir',
                        style: AppTextStyles.buttonLarge.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, bool isPrimary) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.labelSemiBold.copyWith(
            fontSize: isPrimary ? 15 : 12,
            fontWeight: isPrimary ? FontWeight.bold : FontWeight.w600,
            color: isPrimary ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }
}
