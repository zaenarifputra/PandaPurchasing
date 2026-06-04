import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../models/restock_model.dart';
import '../../../../core/utils/dialog_utils.dart';

/// Bottom sheet untuk menambah stok baru ke daftar restock.
/// Sesuai desain Figma: "Tambah Stok Baru"
class TambahStokBaruSheet extends StatefulWidget {
  final List<RestockItem> availableItems;
  final Function(RestockItem item) onTambahItem;

  const TambahStokBaruSheet({
    super.key,
    required this.availableItems,
    required this.onTambahItem,
  });

  @override
  State<TambahStokBaruSheet> createState() => _TambahStokBaruSheetState();
}

class _TambahStokBaruSheetState extends State<TambahStokBaruSheet> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _manualController = TextEditingController();
  final TextEditingController _jumlahController = TextEditingController(text: '10');

  String? _selectedItemId;
  int _jumlah = 10;
  bool _isManualEntry = false;
  String _searchQuery = '';
  String _selectedCategory = 'Semua';

  static const Color _primaryRed = Color(0xFFB71C1C);
  static const Color _lightPink = Color(0xFFFFF7F9);
  static const Color _textPrimary = Color(0xFF201A1A);
  static const Color _textSecondary = Color(0xFF534341);

  List<String> get _categories {
    final cats = <String>{'Semua'};
    for (final item in widget.availableItems) {
      // Infer category from satuan: pcs-like → Barang, else Dimsum
      final cat = _inferCategory(item);
      cats.add(cat);
    }
    return cats.toList();
  }

  String _inferCategory(RestockItem item) {
    final name = item.nama.toLowerCase();
    const barangKeywords = [
      'sumpit', 'sendok', 'garpu', 'sedotan', 'cup', 'gelas', 'mika',
      'box', 'dus', 'kotak', 'kantong', 'plastik', 'tisu', 'tissue',
      'stiker', 'label', 'piring', 'mangkuk', 'tutup',
    ];
    if (barangKeywords.any((kw) => name.contains(kw))) return 'Barang';
    return 'Dimsum';
  }

  List<RestockItem> get _filteredItems {
    var items = widget.availableItems;
    if (_selectedCategory != 'Semua') {
      items = items.where((item) => _inferCategory(item) == _selectedCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      items = items
          .where(
            (item) =>
                item.nama.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }
    return items;
  }

  void _onTambahPressed() {
    if (_isManualEntry) {
      // Tambah dari input manual
      final namaManual = _manualController.text.trim();
      if (namaManual.isEmpty) {
        AppDialogs.showStatusDialog(
          context,
          isSuccess: false,
          title: 'Kolom Belum Lengkap',
          message: 'Masukkan nama item terlebih dahulu.',
        );
        return;
      }
      final manualItem = RestockItem(
        id: 'manual_${DateTime.now().millisecondsSinceEpoch}',
        nama: namaManual,
        sisaStok: 0,
        satuan: 'pcs',
        jumlahRestock: _jumlah,
        isFromMenu: false,
      );
      widget.onTambahItem(manualItem);
    } else {
      // Tambah dari pilihan menu
      if (_selectedItemId == null) {
        AppDialogs.showStatusDialog(
          context,
          isSuccess: false,
          title: 'Pilihan Belum Lengkap',
          message: 'Pilih item bahan baku terlebih dahulu.',
        );
        return;
      }
      final selectedItem = widget.availableItems.firstWhere(
        (item) => item.id == _selectedItemId,
      );
      final updatedItem = selectedItem.copyWith(jumlahRestock: _jumlah);
      widget.onTambahItem(updatedItem);
    }
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _manualController.dispose();
    _jumlahController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  margin: EdgeInsets.symmetric(vertical: 12.h),
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),

              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tambah Stok Baru',
                    style: GoogleFonts.lexend(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(6.w),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: 20.sp,
                        color: _textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),

              // ---- Pilih dari Menu ----
              Text(
                'Pilih dari Menu',
                style: GoogleFonts.lexend(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: _textSecondary,
                ),
              ),
              SizedBox(height: 10.h),

              // Category filter dropdown
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    isExpanded: true,
                    icon: Icon(Icons.keyboard_arrow_down, color: _textSecondary, size: 20.sp),
                    style: GoogleFonts.lexend(
                      fontSize: 13.sp,
                      color: _textPrimary,
                    ),
                    items: _categories.map((cat) {
                      return DropdownMenuItem(
                        value: cat,
                        child: Text(cat),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCategory = val);
                    },
                  ),
                ),
              ),
              SizedBox(height: 10.h),

              // Search bar
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: GoogleFonts.lexend(
                    fontSize: 13.sp,
                    color: _textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Cari bahan makanan...',
                    hintStyle: GoogleFonts.lexend(
                      fontSize: 13.sp,
                      color: const Color(0xFF9E9E9E),
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: const Color(0xFF9E9E9E),
                      size: 20.sp,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            child: Icon(
                              Icons.close,
                              color: const Color(0xFF9E9E9E),
                              size: 18.sp,
                            ),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),

              // Filtered items - show as Wrap chips
              if (_filteredItems.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: Text(
                    'Tidak ada item ditemukan',
                    style: GoogleFonts.lexend(
                      fontSize: 12.sp,
                      color: const Color(0xFF9E9E9E),
                    ),
                  ),
                )
              else
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: _filteredItems.map((item) {
                    final isSelected = _selectedItemId == item.id;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedItemId = isSelected ? null : item.id;
                          _isManualEntry = false;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? _primaryRed.withValues(alpha: 0.1)
                              : Colors.grey[100],
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color:
                                isSelected ? _primaryRed : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isSelected) ...[
                              Icon(
                                Icons.check,
                                size: 13.sp,
                                color: _primaryRed,
                              ),
                              SizedBox(width: 4.w),
                            ],
                            Text(
                              item.nama,
                              style: GoogleFonts.lexend(
                                fontSize: 12.sp,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color:
                                    isSelected ? _primaryRed : _textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              SizedBox(height: 20.h),

              // Divider OR
              Row(
                children: [
                  Expanded(child: Divider(color: Colors.grey[300])),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: Text(
                      'ATAU',
                      style: GoogleFonts.lexend(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[500],
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: Colors.grey[300])),
                ],
              ),
              SizedBox(height: 16.h),

              // Tambah Baru (Luar Menu) checkbox
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isManualEntry = !_isManualEntry;
                    if (_isManualEntry) _selectedItemId = null;
                  });
                },
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 22.w,
                      height: 22.w,
                      decoration: BoxDecoration(
                        color: _isManualEntry ? _primaryRed : Colors.white,
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(
                          color: _isManualEntry
                              ? _primaryRed
                              : Colors.grey[400]!,
                          width: 1.5,
                        ),
                      ),
                      child: _isManualEntry
                          ? Icon(Icons.check, size: 14.sp, color: Colors.white)
                          : null,
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      'Tambah Baru (Luar Menu)',
                      style: GoogleFonts.lexend(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: _textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              // Manual input field
              if (_isManualEntry) ...[
                SizedBox(height: 12.h),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: TextField(
                    controller: _manualController,
                    style: GoogleFonts.lexend(
                      fontSize: 13.sp,
                      color: _textPrimary,
                    ),
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Misal: Sumpit, Plastik Takeaway...',
                      hintStyle: GoogleFonts.lexend(
                        fontSize: 13.sp,
                        color: const Color(0xFF9E9E9E),
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(14.w),
                    ),
                  ),
                ),
              ],
              SizedBox(height: 20.h),

              // Jumlah & Satuan
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Jumlah
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jumlah',
                          style: GoogleFonts.lexend(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: _textSecondary,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Container(
                          padding: EdgeInsets.symmetric(vertical: 8.h),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  if (_jumlah > 1) {
                                    setState(() {
                                      _jumlah--;
                                      _jumlahController.text = _jumlah.toString();
                                    });
                                  }
                                },
                                child: Container(
                                  width: 32.w,
                                  height: 32.w,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: Icon(
                                    Icons.remove,
                                    size: 16.sp,
                                    color: _textPrimary,
                                  ),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              SizedBox(
                                width: 40.w,
                                child: TextField(
                                  controller: _jumlahController,
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.lexend(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w700,
                                    color: _textPrimary,
                                  ),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(vertical: 4.h),
                                    border: InputBorder.none,
                                  ),
                                  onChanged: (val) {
                                    final numVal = int.tryParse(val) ?? 0;
                                    // Strip leading zeros: "02" → "2"
                                    final cleanText = numVal.toString();
                                    if (val != cleanText) {
                                      _jumlahController.text = cleanText;
                                      _jumlahController.selection = TextSelection.fromPosition(
                                        TextPosition(offset: cleanText.length),
                                      );
                                    }
                                    setState(() {
                                      _jumlah = numVal;
                                    });
                                  },
                                ),
                              ),
                              SizedBox(width: 8.w),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _jumlah++;
                                    _jumlahController.text = _jumlah.toString();
                                  });
                                },
                                child: Container(
                                  width: 32.w,
                                  height: 32.w,
                                  decoration: BoxDecoration(
                                    color: _primaryRed,
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: Icon(
                                    Icons.add,
                                    size: 16.sp,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 16.w),

                  // Satuan (fixed to Pcs)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Satuan',
                          style: GoogleFonts.lexend(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: _textSecondary,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Container(
                          padding: EdgeInsets.all(4.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 10.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFFB71C1C),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Text(
                              'Pcs',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.lexend(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),

              // Info box
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: _lightPink,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: _primaryRed.withValues(alpha: 0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18.sp,
                      color: _primaryRed,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'Item ini akan ditambahkan ke daftar restock hari ini. Pastikan jumlah sesuai dengan kapasitas penyimpanan.',
                        style: GoogleFonts.lexend(
                          fontSize: 12.sp,
                          color: _primaryRed,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),

              // CTA Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _onTambahPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryRed,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    'Tambah ke Daftar Restock',
                    style: GoogleFonts.lexend(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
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

}
