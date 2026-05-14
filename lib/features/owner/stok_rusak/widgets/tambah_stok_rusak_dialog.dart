import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/success_dialog.dart';

class TambahStokRusakDialog extends StatefulWidget {
  const TambahStokRusakDialog({super.key});

  @override
  State<TambahStokRusakDialog> createState() => _TambahStokRusakDialogState();
}

class _TambahStokRusakDialogState extends State<TambahStokRusakDialog> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _jumlahController = TextEditingController(text: '0');
  final TextEditingController _alasanController = TextEditingController();

  String? _selectedBahan;
  String _satuan = 'pcs';
  int _jumlah = 0;

  final List<Map<String, String>> _bahanList = [
    {'nama': 'Ayam Potong', 'satuan': 'pcs'},
    {'nama': 'Nasi Putih', 'satuan': 'porsi'},
    {'nama': 'Daging Sapi Slice', 'satuan': 'kg'},
    {'nama': 'Susu UHT Full Cream', 'satuan': 'Karton'},
    {'nama': 'Telur Ayam Kampung', 'satuan': 'Butir'},
  ];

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

  void _simpan() {
    if (_selectedBahan == null || _jumlah <= 0 || _alasanController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap lengkapi bahan, jumlah (minimal 1), dan alasan.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.pop(context); // Close dialog
    showSuccessDialog(
      context: context,
      title: 'Berhasil!',
      message: 'Stok rusak berhasil ditambahkan',
    );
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
                    // Pilih Bahan Baku
                    Text(
                      'Pilih Bahan Baku',
                      style: GoogleFonts.lexend(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF534341),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    
                    // Dropdown simulation
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Column(
                        children: [
                          TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Cari bahan (mis: Ayam Potong)',
                              hintStyle: GoogleFonts.lexend(
                                fontSize: 14.sp,
                                color: Colors.grey[500],
                              ),
                              prefixIcon: Icon(Icons.search, color: Colors.grey[500]),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                            ),
                          ),
                          Divider(height: 1, color: Colors.grey.shade300),
                          Container(
                            constraints: BoxConstraints(maxHeight: 150.h),
                            child: ListView.separated(
                              shrinkWrap: true,
                              itemCount: _bahanList.length,
                              separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey.shade300),
                              itemBuilder: (context, index) {
                                final bahan = _bahanList[index];
                                final isSelected = _selectedBahan == bahan['nama'];
                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      _selectedBahan = bahan['nama'];
                                      _satuan = bahan['satuan']!;
                                    });
                                  },
                                  child: Container(
                                    color: isSelected ? Colors.red.shade50 : null,
                                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          bahan['nama']!,
                                          style: GoogleFonts.lexend(
                                            fontSize: 14.sp,
                                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                          ),
                                        ),
                                        Container(
                                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                          decoration: BoxDecoration(
                                            color: Colors.grey[200],
                                            borderRadius: BorderRadius.circular(4.r),
                                          ),
                                          child: Text(
                                            bahan['satuan']!,
                                            style: GoogleFonts.lexend(
                                              fontSize: 12.sp,
                                              color: Colors.grey[700],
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
                                      isDense: true,
                                      contentPadding: EdgeInsets.zero,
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
                                Text(
                                  _satuan,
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
                          borderSide: const BorderSide(color: Color(0xFFB71C1C)),
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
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
                      onPressed: _simpan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB71C1C),
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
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
