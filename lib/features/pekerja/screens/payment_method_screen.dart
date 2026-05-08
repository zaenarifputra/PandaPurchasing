import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/cart_provider.dart';
import 'transaction_success_screen.dart';

/// Halaman Pilih Metode Pembayaran.
/// Menampilkan total tagihan dan opsi Tunai / QRIS.
class PaymentMethodScreen extends ConsumerStatefulWidget {
  const PaymentMethodScreen({super.key});

  @override
  ConsumerState<PaymentMethodScreen> createState() =>
      _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends ConsumerState<PaymentMethodScreen> {
  String? _selectedMethod;

  @override
  Widget build(BuildContext context) {
    final totalPrice = ref.watch(cartTotalPriceProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          color: AppColors.textPrimary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Pilih Metode Pembayaran',
          style: AppTextStyles.heading1.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // Subtitle
            Text(
              'Silakan pilih cara pembayaran yang Anda inginkan',
              style: AppTextStyles.bodyMedium.copyWith(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 24),

            // Total tagihan
            Center(
              child: Column(
                children: [
                  Text(
                    'TOTAL TAGIHAN',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rp ${_formatPrice(totalPrice)}',
                    style: AppTextStyles.heading1.copyWith(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Payment options
            _buildPaymentOption(
              icon: Icons.payments_outlined,
              title: 'Tunai (Cash)',
              subtitle: 'Bayar langsung di kasir',
              value: 'Tunai',
            ),

            const SizedBox(height: 12),

            _buildPaymentOption(
              icon: Icons.qr_code_2,
              title: 'QRIS',
              subtitle: '',
              value: 'QRIS',
            ),

            const Spacer(),

            // Tombol Lanjut
            SizedBox(
              width: double.infinity,
              child: Material(
                color: _selectedMethod != null
                    ? AppColors.primary
                    : const Color(0xFFCCCCCC),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: _selectedMethod != null ? _onLanjut : null,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                        'Lanjut',
                        style: AppTextStyles.buttonLarge.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
  }) {
    final isSelected = _selectedMethod == value;

    return Material(
      color: isSelected
          ? AppColors.primary.withValues(alpha: 0.08)
          : const Color(0xFFF9F9F9),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => setState(() => _selectedMethod = value),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? AppColors.primary : const Color(0xFFE8E8E8),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.1)
                      : const Color(0xFFF0F0F0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.labelSemiBold.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.radio_button_checked,
                  color: AppColors.primary,
                  size: 22,
                )
              else
                Icon(
                  Icons.radio_button_off,
                  color: AppColors.textSecondary.withValues(alpha: 0.4),
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _onLanjut() {
    // Clear cart & navigasi ke success
    final total = ref.read(cartTotalPriceProvider);
    ref.read(cartProvider.notifier).clearCart();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => TransactionSuccessScreen(
          totalAmount: total,
          paymentMethod: _selectedMethod!,
        ),
      ),
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }
}
