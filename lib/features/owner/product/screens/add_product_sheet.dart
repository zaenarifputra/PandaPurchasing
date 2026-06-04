import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/utils/dialog_utils.dart';
import '../../../../data/services/app_notification_service.dart';
import '../../../../models/product_model.dart';
import '../../../../providers/product_provider.dart';
import '../../../../providers/repository_providers.dart';
import '../../../../providers/stock_provider.dart';

class AddProductSheet extends ConsumerStatefulWidget {
  const AddProductSheet({super.key});

  @override
  ConsumerState<AddProductSheet> createState() => _AddProductSheetState();
}

class _AddProductSheetState extends ConsumerState<AddProductSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _variantController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  String _selectedCategory = 'Kukus Besar';
  String _selectedStockUnit = 'pcs';
  String _selectedStockCategory = 'Dimsum';
  bool _isSubmitting = false;
  final List<String> _customCategories = [];
  static const List<String> _defaultCategories = [
    'Kukus Besar',
    'Kukus Kecil',
    'Mentai Series',
  ];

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
                    if (!_customCategories.contains(newCategory) &&
                        !_defaultCategories.contains(newCategory)) {
                      _customCategories.add(newCategory);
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

  String _categoryId(String label) {
    switch (label) {
      case 'Kukus Kecil':
        return 'kukus_kecil';
      case 'Mentai Series':
        return 'mentai';
      case 'Kukus Besar':
        return 'kukus_besar';
      default:
        return _slugify(label);
    }
  }

  String _categoryName(String label) {
    switch (label) {
      case 'Kukus Kecil':
        return 'Dimsum Kukus Kecil';
      case 'Mentai Series':
        return 'Dimsum Mentai';
      case 'Kukus Besar':
        return 'Dimsum Kukus Besar';
      default:
        return label;
    }
  }

  List<String> _categoryLabels(AsyncValue<List<ProductCategory>> asyncValue) {
    final labels = <String>[..._defaultCategories, ..._customCategories];

    asyncValue.whenData((categories) {
      for (final category in categories) {
        final label = _categoryLabelFromProductCategory(category);
        if (!labels.contains(label)) labels.add(label);
      }
    });

    return labels;
  }

  String _categoryLabelFromProductCategory(ProductCategory category) {
    switch (category.id) {
      case 'kukus_besar':
        return 'Kukus Besar';
      case 'kukus_kecil':
        return 'Kukus Kecil';
      case 'mentai':
        return 'Mentai Series';
      case 'mix':
        return 'Mix';
      default:
        return category.name.replaceFirst('Dimsum ', '');
    }
  }

  String _slugify(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }

  int _parsePrice() {
    final digits = _priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final description = _variantController.text.trim();
    final price = _parsePrice();

    if (name.isEmpty || description.isEmpty || price <= 0) {
      AppDialogs.showStatusDialog(
        context,
        isSuccess: false,
        title: 'Kolom Belum Lengkap',
        message: 'Nama produk, jumlah/varian, dan harga harus diisi.',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final repository = ref.read(productRepositoryProvider);
      final product = Product(
        id: '0',
        name: name,
        categoryId: _categoryId(_selectedCategory),
        categoryName: _categoryName(_selectedCategory),
        description: description,
        price: price,
        stockUnit: _selectedStockUnit,
        stockCategory: _selectedStockCategory,
      );

      final created = await repository.createProduct(product);
      await AppNotificationService().createNotification(
        type: 'produk',
        title: 'Produk Ditambahkan',
        message: '${created.name} berhasil ditambahkan ke daftar produk.',
        sourceTable: 'produk',
        sourceId: created.id,
      );

      ref.invalidate(productsProvider);
      ref.invalidate(productsByCategoryProvider);
      ref.invalidate(filteredProductsProvider);
      ref.invalidate(allStockItemsProvider);
      ref.invalidate(criticalStockItemsProvider);
      ref.invalidate(lowStockItemsProvider);

      if (mounted) {
        Navigator.pop(context, 'Produk baru berhasil ditambahkan.');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        AppDialogs.showStatusDialog(
          context,
          isSuccess: false,
          title: 'Gagal Menyimpan',
          message: e.toString(),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final categoryLabels = _categoryLabels(categoriesAsync);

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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tambah Produk',
                  style: GoogleFonts.lexend(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E1E1E),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // Nama Produk
            _buildLabel('Nama Produk'),
            SizedBox(height: 8.h),
            _buildTextField(
              hint: 'Masukkan nama produk',
              controller: _nameController,
            ),
            SizedBox(height: 20.h),

            // Kategori Menu
            _buildLabel('Kategori Menu'),
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                ...categoryLabels.map((c) => _buildCategoryChip(c)),
                _buildAddCategoryChip(),
              ],
            ),
            SizedBox(height: 20.h),

            // Jumlah/Isi Varian
            _buildLabel('Jumlah/Varian'),
            SizedBox(height: 8.h),
            _buildTextField(
              hint: 'Contoh: Isi 4 pcs',
              controller: _variantController,
            ),
            SizedBox(height: 20.h),

            _buildLabel('Satuan Restock'),
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                _buildStockUnitChip('Pcs', 'pcs'),
              ],
            ),
            SizedBox(height: 20.h),

            _buildLabel('Kategori Restock'),
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                _buildStockCategoryChip('Dimsum'),
                _buildStockCategoryChip('Barang'),
              ],
            ),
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
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB71C1C),
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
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

  Widget _buildTextField({
    required String hint,
    TextEditingController? controller,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.lexend(fontSize: 14.sp, color: Colors.grey[400]),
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

  Widget _buildStockUnitChip(String label, String value) {
    final isSelected = _selectedStockUnit == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedStockUnit = value),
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

  Widget _buildStockCategoryChip(String label) {
    final isSelected = _selectedStockCategory == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedStockCategory = label),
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
