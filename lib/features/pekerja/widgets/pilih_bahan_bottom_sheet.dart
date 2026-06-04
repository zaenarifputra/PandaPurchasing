import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Bottom sheet untuk memilih bahan mix sesuai isi produk.
/// Digunakan saat user klik produk "Mix" atau "Premium Mix" di Kasir.
class PilihBahanBottomSheet extends StatefulWidget {
  final String title;
  final int maxSelection;
  final List<String> availableBahan;
  final List<String> initialSelection;
  final void Function(List<String> selectedBahan, String preparation) onConfirm;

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
  late Map<String, int> _counts;
  String _selectedPreparation = 'Kukus';
  String _selectedMentaiVariation = 'Mentai Original';

  static const List<String> _mentaiVariations = [
    'Mentai Original',
    'Mentai Spicy Deluxe',
    'Mentai Cheese',
    'Mentai Mayo',
    'Mentai Seaweed',
    'Ayam Mentai',
  ];

  int get _selectedCount =>
      _counts.values.fold(0, (total, count) => total + count);

  @override
  void initState() {
    super.initState();
    _counts = {for (final bahan in widget.availableBahan) bahan: 0};
    for (final bahan in widget.initialSelection) {
      if (_counts.containsKey(bahan)) {
        _counts[bahan] = (_counts[bahan] ?? 0) + 1;
      }
    }
  }

  void _addItem(String bahan) {
    setState(() {
      if (_selectedCount >= widget.maxSelection) return;
      _counts[bahan] = (_counts[bahan] ?? 0) + 1;
    });
  }

  void _removeItem(String bahan) {
    setState(() {
      final current = _counts[bahan] ?? 0;
      if (current <= 0) return;
      _counts[bahan] = current - 1;
    });
  }

  Future<void> _showIncompleteMixDialog() {
    final remaining = widget.maxSelection - _selectedCount;

    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder:
          (dialogContext) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.primary,
                      size: 42,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Mix Belum Lengkap',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.heading2.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _selectedCount == 0
                        ? 'Pilih tepat ${widget.maxSelection} bahan terlebih dahulu sebelum konfirmasi.'
                        : 'Mix wajib tepat ${widget.maxSelection} bahan. Tambahkan $remaining bahan lagi untuk melanjutkan.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Pilih Bahan',
                        style: AppTextStyles.labelSemiBold.copyWith(
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  void _confirmSelection() {
    if (_selectedCount != widget.maxSelection) {
      _showIncompleteMixDialog();
      return;
    }

    final selected = <String>[
      for (final entry in _counts.entries)
        for (var i = 0; i < entry.value; i++) entry.key,
    ];
    final preparationText = _selectedPreparation == 'Mentai'
        ? 'Mentai - $_selectedMentaiVariation'
        : _selectedPreparation;
    widget.onConfirm(selected, preparationText);
    Navigator.of(context).pop();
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
                '${widget.title} (wajib ${widget.maxSelection})',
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

          // PILIH CARA MASAK SECTION
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Cara Masak',
              style: AppTextStyles.labelSemiBold.copyWith(
                fontSize: 14,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildPrepOption('Kukus', Icons.soup_kitchen_outlined),
              const SizedBox(width: 10),
              _buildPrepOption('Bakar', Icons.local_fire_department_outlined),
              const SizedBox(width: 10),
              _buildPrepOption('Mentai', Icons.workspace_premium_outlined),
            ],
          ),

          if (_selectedPreparation == 'Mentai') ...[
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Variasi Mentai',
                style: AppTextStyles.labelSemiBold.copyWith(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE8E8E8)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedMentaiVariation,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  dropdownColor: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedMentaiVariation = val;
                      });
                    }
                  },
                  items: _mentaiVariations.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          const SizedBox(height: 16),

          // PILIH BAHAN SECTION TITLE
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Pilih Bahan Mix',
              style: AppTextStyles.labelSemiBold.copyWith(
                fontSize: 14,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),

          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 220),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: widget.availableBahan.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final bahan = widget.availableBahan[index];
                final count = _counts[bahan] ?? 0;
                final canAdd = _selectedCount < widget.maxSelection;

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color:
                        count > 0
                            ? AppColors.primary.withValues(alpha: 0.06)
                            : const Color(0xFFFAFAFA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          count > 0
                              ? AppColors.primary.withValues(alpha: 0.24)
                              : const Color(0xFFE8E8E8),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          bahan,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                            fontWeight:
                                count > 0 ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ),
                      _buildStepperButton(
                        icon: Icons.remove,
                        enabled: count > 0,
                        onTap: () => _removeItem(bahan),
                      ),
                      Container(
                        width: 42,
                        alignment: Alignment.center,
                        child: Text(
                          '$count',
                          style: AppTextStyles.labelSemiBold.copyWith(
                            fontSize: 15,
                            color:
                                count > 0
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      _buildStepperButton(
                        icon: Icons.add,
                        enabled: canAdd,
                        onTap: () => _addItem(bahan),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Total pilihan harus sesuai isi produk. Bahan boleh dipilih lebih dari satu kali.',
              style: AppTextStyles.bodyMedium.copyWith(
                fontSize: 12,
                color: AppColors.textSecondary,
                height: 1.35,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Footer: counter + konfirmasi
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Terpilih\n$_selectedCount/${widget.maxSelection} pcs',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Material(
                color:
                    _selectedCount == widget.maxSelection
                        ? AppColors.primary
                        : const Color(0xFFCCCCCC),
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: _confirmSelection,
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

  Widget _buildStepperButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return Material(
      color:
          enabled
              ? Colors.white
              : AppColors.textSecondary.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color:
                  enabled
                      ? AppColors.primary.withValues(alpha: 0.4)
                      : Colors.transparent,
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: enabled ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildPrepOption(String label, IconData icon) {
    final isSelected = _selectedPreparation == label;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedPreparation = label;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.08)
                : const Color(0xFFFAFAFA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : const Color(0xFFE8E8E8),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                size: 20,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
