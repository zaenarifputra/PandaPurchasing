import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Bottom sheet untuk memilih bahan mix (maks. 4 item).
/// Digunakan saat user klik produk "Mix" atau "Premium Mix" di Kasir.
class PilihBahanBottomSheet extends StatefulWidget {
  final String title;
  final int maxSelection;
  final List<String> availableBahan;
  final List<String> initialSelection;
  final ValueChanged<List<String>> onConfirm;

  const PilihBahanBottomSheet({
    super.key,
    this.title = 'Pilih Bahan Mix',
    this.maxSelection = 4,
    required this.availableBahan,
    this.initialSelection = const [],
    required this.onConfirm,
  });

  @override
  State<PilihBahanBottomSheet> createState() => _PilihBahanBottomSheetState();
}

class _PilihBahanBottomSheetState extends State<PilihBahanBottomSheet> {
  late List<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = List.from(widget.initialSelection);
  }

  void _toggleItem(String bahan) {
    setState(() {
      if (_selected.contains(bahan)) {
        _selected.remove(bahan);
      } else if (_selected.length < widget.maxSelection) {
        _selected.add(bahan);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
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
                '${widget.title} (maks. ${widget.maxSelection})',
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

          // Bahan list
          ...widget.availableBahan.map((bahan) {
            final isChecked = _selected.contains(bahan);
            return InkWell(
              onTap: () => _toggleItem(bahan),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      bahan,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: isChecked
                            ? AppColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: isChecked
                              ? AppColors.primary
                              : const Color(0xFFCCCCCC),
                          width: 2,
                        ),
                      ),
                      child: isChecked
                          ? const Icon(
                              Icons.check,
                              size: 16,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 16),

          // Footer: counter + konfirmasi
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Terpilih\n${_selected.length}/${widget.maxSelection} dipilih',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Material(
                color: _selected.isNotEmpty
                    ? AppColors.primary
                    : const Color(0xFFCCCCCC),
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: _selected.isNotEmpty
                      ? () {
                          widget.onConfirm(_selected);
                          Navigator.of(context).pop();
                        }
                      : null,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 10,
                    ),
                    child: Text(
                      'Konfirmasi',
                      style: AppTextStyles.labelSemiBold.copyWith(
                        fontSize: 13,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
