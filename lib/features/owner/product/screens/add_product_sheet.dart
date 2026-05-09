import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/utils/dialog_utils.dart';

class AddProductSheet extends StatefulWidget {
  const AddProductSheet({super.key});

  @override
  State<AddProductSheet> createState() => _AddProductSheetState();
}

class _AddProductSheetState extends State<AddProductSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _variantController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  String _selectedCategory = 'Kukus Besar';
  final List<String> _categories = ['Kukus Besar', 'Kukus Kecil', 'Mentai Series'];

  @override
  void dispose() {
    _nameController.dispose();
    _variantController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _showAddCategoryDialog() {
    final TextEditingController categoryController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            'Tambah Kategori Baru',
            style: GoogleFonts.lexend(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E1E1E),
            ),
          ),
          content: TextField(
            controller: categoryController,
            decoration: InputDecoration(
              hintText: 'Nama Kategori',
              hintStyle: GoogleFonts.lexend(
                fontSize: 14.sp,
                color: Colors.grey[400],
              ),
              filled: true,
              fillColor: const Color(0xFFF5F5F5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Batal',
                style: GoogleFonts.lexend(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final newCategory = categoryController.text.trim();
                if (newCategory.isNotEmpty) {
                  setState(() {
                    if (!_categories.contains(newCategory)) {
                      _categories.add(newCategory);
                    }
                    _selectedCategory = newCategory;
                  });
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB71C1C),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                'Simpan',
                style: GoogleFonts.lexend(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      padding: EdgeInsets.only(
        left: 24.w,
        right: 24.w,
        top: 24.h,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24.h,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 24.h),
            
            // Title
            Text(
              'Tambah Produk',
              style: GoogleFonts.lexend(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E1E1E),
              ),
            ),
            SizedBox(height: 24.h),

            // Nama Produk
            _buildLabel('Nama Produk'),
            SizedBox(height: 8.h),
            _buildTextField(hint: 'Masukkan nama produk', controller: _nameController),
            SizedBox(height: 20.h),

            // Kategori Menu
            _buildLabel('Kategori Menu'),
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                ..._categories.map((c) => _buildCategoryChip(c)),
                _buildAddCategoryChip(),
              ],
            ),
            SizedBox(height: 20.h),

            // Jumlah/Isi Varian
            _buildLabel('Jumlah/Varian'),
            SizedBox(height: 8.h),
            _buildTextField(hint: 'Contoh: Isi 4 pcs', controller: _variantController),
            SizedBox(height: 20.h),

            // Harga Jual
            _buildLabel('Harga Jual'),
            SizedBox(height: 8.h),
            _buildTextField(
              hint: 'Rp 0',
              controller: _priceController,
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 32.h),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_nameController.text.trim().isEmpty || 
                      _variantController.text.trim().isEmpty || 
                      _priceController.text.trim().isEmpty) {
                    AppDialogs.showStatusDialog(
                      context,
                      isSuccess: false,
                      title: 'Kolom Belum Lengkap',
                      message: 'Semua kolom harus diisi terlebih dahulu.',
                    );
                    return;
                  }

                  Navigator.pop(context);
                  AppDialogs.showStatusDialog(
                    context,
                    isSuccess: true,
                    title: 'Berhasil',
                    message: 'Produk baru berhasil ditambahkan.',
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB71C1C),
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  'Tambah Produk',
                  style: GoogleFonts.lexend(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.lexend(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF1E1E1E),
      ),
    );
  }

  Widget _buildTextField({required String hint, TextEditingController? controller, TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.lexend(
          fontSize: 14.sp,
          color: Colors.grey[400],
        ),
        filled: true,
        fillColor: const Color(0xFFF5F5F5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      ),
    );
  }

  Widget _buildCategoryChip(String label) {
    final isSelected = _selectedCategory == label;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedCategory = label);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFB71C1C) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Text(
          label,
          style: GoogleFonts.lexend(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF757575),
          ),
        ),
      ),
    );
  }

  Widget _buildAddCategoryChip() {
    return GestureDetector(
      onTap: _showAddCategoryDialog,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: const Color(0xFFB71C1C)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add, color: Color(0xFFB71C1C), size: 16),
            SizedBox(width: 4.w),
            Text(
              'Tambah Baru',
              style: GoogleFonts.lexend(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFFB71C1C),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
