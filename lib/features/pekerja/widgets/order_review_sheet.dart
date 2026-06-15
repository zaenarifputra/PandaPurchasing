import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/cart_model.dart';
import '../providers/cart_provider.dart';

/// Bottom sheet review pesanan sebelum ke metode pembayaran.
/// Layout mirip "Pilih Bahan Mix" — setengah layar, list item + total.
/// Mendukung +/- quantity dan batalkan seluruh pesanan.
class OrderReviewSheet extends ConsumerStatefulWidget {
  final void Function(String plasticSize) onLanjut;

  const OrderReviewSheet({super.key, required this.onLanjut});

  @override
  ConsumerState<OrderReviewSheet> createState() => _OrderReviewSheetState();
}

class _OrderReviewSheetState extends ConsumerState<OrderReviewSheet> {
  static const _plasticOptions = ['Plastik Kecil', 'Plastik Besar'];

  String _selectedPlastic = _plasticOptions.first;

  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(cartProvider);
    final totalPrice = ref.watch(cartTotalPriceProvider);

    // Auto-close sheet jika cart kosong (setelah batalkan/hapus semua)
    if (cartItems.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) Navigator.of(context).pop();
      });
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Title + Close
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ringkasan Pesanan',
                style: AppTextStyles.labelSemiBold.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: const Icon(Icons.close, size: 22),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Cart items list with +/- controls
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.35,
            ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: cartItems.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = cartItems[index];
                return _buildCartItemRow(context, ref, item);
              },
            ),
          ),

          const Divider(height: 24),

          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Plastik',
              style: AppTextStyles.labelSemiBold.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children:
                _plasticOptions
                    .map(
                      (option) => Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: option == _plasticOptions.first ? 8 : 0,
                            left: option == _plasticOptions.last ? 8 : 0,
                          ),
                          child: _buildPlasticOption(option),
                        ),
                      ),
                    )
                    .toList(),
          ),

          const Divider(height: 24),

          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total\n${cartItems.length} item',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                'Rp ${_formatPrice(totalPrice)}',
                style: AppTextStyles.heading1.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Tombol lanjut ke pembayaran
          SizedBox(
            width: double.infinity,
            child: Material(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                  widget.onLanjut(_selectedPlastic);
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Lanjut ke Pembayaran',
                          style: AppTextStyles.buttonLarge.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Tombol batalkan pesanan
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => _showBatalkanDialog(context, ref),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              child: Text(
                'Batalkan Pesanan',
                style: AppTextStyles.labelSemiBold.copyWith(
                  fontSize: 14,
                  color: Colors.red[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildPlasticOption(String option) {
    final selected = _selectedPlastic == option;

    return InkWell(
      onTap: () => setState(() => _selectedPlastic = option),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color:
              selected
                  ? AppColors.primary.withValues(alpha: 0.08)
                  : const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : const Color(0xFFE8E8E8),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? AppColors.primary : AppColors.textSecondary,
              size: 16,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                option,
                style: AppTextStyles.labelSemiBold.copyWith(
                  fontSize: 12,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItemRow(BuildContext context, WidgetRef ref, CartItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          // Quantity controls: - [qty] +
          Container(
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Minus button
                _buildQtyButton(
                  icon:
                      item.quantity <= 1
                          ? Icons.delete_outline_rounded
                          : Icons.remove_rounded,
                  color:
                      item.quantity <= 1 ? Colors.red[400]! : AppColors.primary,
                  onTap: () {
                    ref
                        .read(cartProvider.notifier)
                        .decrementItem(
                          item.product.id,
                          catatan: item.catatan,
                          selectedBahan: item.selectedBahan,
                        );
                  },
                ),
                // Quantity display
                Container(
                  constraints: const BoxConstraints(minWidth: 28),
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Center(
                    child: Text(
                      '${item.quantity}',
                      style: AppTextStyles.labelSemiBold.copyWith(
                        fontSize: 13,
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                // Plus button
                _buildQtyButton(
                  icon: Icons.add_rounded,
                  color: AppColors.primary,
                  onTap: () {
                    ref
                        .read(cartProvider.notifier)
                        .addItem(
                          item.product,
                          selectedBahan: item.selectedBahan,
                          catatan: item.catatan,
                        );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // Name + bahan mix
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name +
                      (item.catatan != null ? ' (${item.catatan})' : ''),
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.selectedBahan.isNotEmpty)
                  Text(
                    _formatSelectedBahan(item.selectedBahan),
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Price
          Text(
            'Rp ${_formatPrice(item.totalPrice)}',
            style: AppTextStyles.labelSemiBold.copyWith(
              fontSize: 13,
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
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

  Widget _buildQtyButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }

  void _showBatalkanDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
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
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.orange[700],
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Batalkan Pesanan?',
                    style: AppTextStyles.heading2.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Semua item di keranjang akan dihapus.\nAnda yakin ingin membatalkan?',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.grey[600],
                      fontSize: 14,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  // Buttons row
                  Row(
                    children: [
                      // Kembali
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
                            'Kembali',
                            style: AppTextStyles.labelSemiBold.copyWith(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Ya, Batalkan
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            ref.read(cartProvider.notifier).clearCart();
                            Navigator.pop(dialogContext); // close dialog
                            // Sheet will auto-close because cart is empty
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
                            'Ya, Batalkan',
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

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }
}
