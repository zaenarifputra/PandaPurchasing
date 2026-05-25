import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/dialog_utils.dart';
import '../../../../models/stock_model.dart';
import '../../../../providers/stock_provider.dart';

class TambahStokRusakDialog extends ConsumerStatefulWidget {
  final Future<void> Function(
    String stockItemId,
    String stockItemName,
    int quantity,
    StockUnit unit,
    DamageCategory category,
    String notes,
  )?
  onSubmit;

  const TambahStokRusakDialog({super.key, this.onSubmit});

  @override
  ConsumerState<TambahStokRusakDialog> createState() =>
      _TambahStokRusakDialogState();
}

class _TambahStokRusakDialogState extends ConsumerState<TambahStokRusakDialog> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _jumlahController = TextEditingController(
    text: '0',
  );
  final TextEditingController _alasanController = TextEditingController();

  StockItem? _selectedItem;
  DamageCategory _selectedCategory = DamageCategory.rusak;
  int _jumlah = 0;
  bool _isSubmitting = false;

  final List<DamageCategory> _categories = DamageCategory.values;

  void _increment() {
    setState(() {
      _jumlah++;
      _jumlahController.text = _jumlah.toString();
    });
  }

  void _decrement() {
    if (_jumlah > 0) {
      setState(() {
        _jumlah--;
        _jumlahController.text = _jumlah.toString();
      });
    }
  }

  String _categoryLabel(DamageCategory cat) {
    switch (cat) {
      case DamageCategory.kadaluarsa:
        return 'Kadaluarsa';
      case DamageCategory.pecah:
        return 'Pecah';
      case DamageCategory.rusak:
        return 'Rusak';
      case DamageCategory.tumpah:
        return 'Tumpah';
      case DamageCategory.lainnya:
        return 'Lainnya';
    }
  }

  Future<void> _simpan() async {
    if (_selectedItem == null ||
        _jumlah <= 0 ||
        _alasanController.text.trim().isEmpty) {
      await AppDialogs.showStatusDialog(
        context,
        isSuccess: false,
        title: 'Kolom Belum Lengkap',
        message: 'Harap lengkapi bahan, jumlah (minimal 1), dan alasan.',
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      if (widget.onSubmit != null) {
        await widget.onSubmit!(
          _selectedItem!.id,
          _selectedItem!.name,
          _jumlah,
          _selectedItem!.unit,
          _selectedCategory,
          _alasanController.text.trim(),
        );
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _jumlahController.dispose();
    _alasanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stockItemsAsync = ref.watch(allStockItemsProvider);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.zero,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 16.w, 16.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tambah Stok Rusak',
                    style: AppTextStyles.heading2.copyWith(fontSize: 18.sp),
                  ),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.close, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: Colors.red.shade100),

            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Pilih Bahan Baku from Supabase
                    Text(
                      'Pilih Bahan Baku',
                      style: GoogleFonts.lexend(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF534341),
                      ),
                    ),
                    SizedBox(height: 8.h),

                    stockItemsAsync.when(
                      data: (stockItems) {
                        final query = _searchController.text.toLowerCase();
                        final filtered =
                            query.isEmpty
                                ? stockItems
                                : stockItems
                                    .where(
                                      (s) =>
                                          s.name.toLowerCase().contains(query),
                                    )
                                    .toList();

                        return Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Column(
                            children: [
                              TextField(
                                controller: _searchController,
                                decoration: InputDecoration(
                                  hintText: 'Cari bahan...',
                                  hintStyle: GoogleFonts.lexend(
                                    fontSize: 14.sp,
                                    color: Colors.grey[500],
                                  ),
                                  prefixIcon: Icon(
                                    Icons.search,
                                    color: Colors.grey[500],
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 12.h,
                                  ),
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                              Divider(height: 1, color: Colors.grey.shade300),
                              Container(
                                constraints: BoxConstraints(maxHeight: 150.h),
                                child:
                                    filtered.isEmpty
                                        ? Padding(
                                          padding: EdgeInsets.all(16.w),
                                          child: Text(
                                            'Tidak ada bahan ditemukan',
                                            style: GoogleFonts.lexend(
                                              fontSize: 13.sp,
                                              color: Colors.grey[500],
                                            ),
                                          ),
                                        )
                                        : ListView.separated(
                                          shrinkWrap: true,
                                          itemCount: filtered.length,
                                          separatorBuilder:
                                              (context, index) => Divider(
                                                height: 1,
                                                color: Colors.grey.shade300,
                                              ),
                                          itemBuilder: (context, index) {
                                            final item = filtered[index];
                                            final isSelected =
                                                _selectedItem?.id == item.id;
                                            return InkWell(
                                              onTap: () {
                                                setState(() {
                                                  _selectedItem = item;
                                                });
                                              },
                                              child: Container(
                                                color:
                                                    isSelected
                                                        ? Colors.red.shade50
                                                        : null,
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 12.w,
                                                  vertical: 12.h,
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      item.name,
                                                      style: GoogleFonts.lexend(
                                                        fontSize: 14.sp,
                                                        fontWeight:
                                                            isSelected
                                                                ? FontWeight
                                                                    .w600
                                                                : FontWeight
                                                                    .normal,
                                                      ),
                                                    ),
                                                    Container(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                            horizontal: 8.w,
                                                            vertical: 4.h,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: Colors.grey[200],
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              4.r,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        item.unit.displayName,
                                                        style:
                                                            GoogleFonts.lexend(
                                                              fontSize: 12.sp,
                                                              color:
                                                                  Colors
                                                                      .grey[700],
                                                            ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                              ),
                            ],
                          ),
                        );
                      },
                      loading:
                          () => const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(
                                color: Color(0xFFB71C1C),
                              ),
                            ),
                          ),
                      error:
                          (_, __) => Text(
                            'Gagal memuat data bahan',
                            style: GoogleFonts.lexend(color: Colors.red),
                          ),
                    ),
                    SizedBox(height: 16.h),

                    // Kategori Kerusakan
                    Text(
                      'Kategori Kerusakan',
                      style: GoogleFonts.lexend(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF534341),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children:
                          _categories.map((cat) {
                            final isSelected = _selectedCategory == cat;
                            return GestureDetector(
                              onTap:
                                  () => setState(() => _selectedCategory = cat),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 8.h,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      isSelected
                                          ? const Color(0xFFB71C1C)
                                          : Colors.white,
                                  borderRadius: BorderRadius.circular(20.r),
                                  border: Border.all(
                                    color:
                                        isSelected
                                            ? const Color(0xFFB71C1C)
                                            : Colors.grey[300]!,
                                  ),
                                ),
                                child: Text(
                                  _categoryLabel(cat),
                                  style: GoogleFonts.lexend(
                                    fontSize: 12.sp,
                                    fontWeight:
                                        isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                    color:
                                        isSelected
                                            ? Colors.white
                                            : Colors.grey[700],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                    ),
                    SizedBox(height: 16.h),

                    // Jumlah Rusak
                    Text(
                      'Jumlah Rusak',
                      style: GoogleFonts.lexend(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF534341),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 48.h,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _jumlahController,
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.lexend(
                                      fontSize: 16.sp,
                                      color: Colors.red[700],
                                      fontWeight: FontWeight.w500,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      disabledBorder: InputBorder.none,
                                      isDense: true,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                    onChanged: (val) {
                                      final numVal = int.tryParse(val) ?? 0;
                                      final cleanText = numVal.toString();
                                      if (val != cleanText) {
                                        _jumlahController.text = cleanText;
                                        _jumlahController.selection =
                                            TextSelection.fromPosition(
                                              TextPosition(
                                                offset: cleanText.length,
                                              ),
                                            );
                                      }
                                      setState(() {
                                        _jumlah = numVal;
                                      });
                                    },
                                  ),
                                ),
                                Text(
                                  _selectedItem?.unit.displayName ?? 'pcs',
                                  style: GoogleFonts.lexend(
                                    fontSize: 14.sp,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: InkWell(
                            onTap: _decrement,
                            borderRadius: BorderRadius.circular(8.r),
                            child: Padding(
                              padding: EdgeInsets.all(12.w),
                              child: Icon(Icons.remove, size: 24.sp),
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: InkWell(
                            onTap: _increment,
                            borderRadius: BorderRadius.circular(8.r),
                            child: Padding(
                              padding: EdgeInsets.all(12.w),
                              child: Icon(Icons.add, size: 24.sp),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),

                    // Alasan Kerusakan
                    Text(
                      'Alasan Kerusakan',
                      style: GoogleFonts.lexend(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF534341),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    TextField(
                      controller: _alasanController,
                      decoration: InputDecoration(
                        hintText: 'Masukkan Alasan',
                        hintStyle: GoogleFonts.lexend(
                          fontSize: 14.sp,
                          color: Colors.grey[500],
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: const BorderSide(
                            color: Color(0xFFB71C1C),
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Divider(height: 1, color: Colors.red.shade100),

            // Buttons
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        side: BorderSide(color: Colors.grey.shade400),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        'Batal',
                        style: GoogleFonts.lexend(
                          fontSize: 16.sp,
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _simpan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB71C1C),
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child:
                          _isSubmitting
                              ? SizedBox(
                                width: 20.w,
                                height: 20.w,
                                child: const CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                              : Text(
                                'Simpan',
                                style: GoogleFonts.lexend(
                                  fontSize: 16.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
