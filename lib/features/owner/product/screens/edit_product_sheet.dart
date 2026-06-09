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

// TODO: Refactor to use Product model instead of ProductVariant
class EditProductSheet extends ConsumerStatefulWidget {
  final Product product; // Changed from ProductVariant

  const EditProductSheet({super.key, required this.product});

  @override
  ConsumerState<EditProductSheet> createState() => _EditProductSheetState();
}

class _EditProductSheetState extends ConsumerState<EditProductSheet> {
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _priceController;
  late String _selectedCategory;
  bool _isSubmitting = false;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product.name);
    _descController = TextEditingController(text: widget.product.description);
    _priceController = TextEditingController(
      text: widget.product.price.toString(),
    );
    _selectedCategory = _categoryLabelFromProductCategory(
      ProductCategory(
        id: widget.product.categoryId,
        name: widget.product.categoryName,
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  int _parsePrice() {
    final digits = _priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  String _categoryId(String label, List<ProductCategory> categories) {
    for (final category in categories) {
      if (_categoryLabelFromProductCategory(category) == label) {
        return category.id;
      }
    }
    return _slugify(label);
  }

  String _categoryName(String label, List<ProductCategory> categories) {
    for (final category in categories) {
      if (_categoryLabelFromProductCategory(category) == label) {
        return category.name;
      }
    }
    return label;
  }

  List<String> _categoryLabels(AsyncValue<List<ProductCategory>> asyncValue) {
    final labels = <String>[];
    asyncValue.whenData((categories) {
      for (final category in categories) {
        if (category.id.toLowerCase() == 'saos') continue;
        final label = _categoryLabelFromProductCategory(category);
        if (!labels.contains(label)) labels.add(label);
      }
    });
    if (!labels.contains(_selectedCategory)) labels.add(_selectedCategory);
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

  bool _looksLikeStockOnlyItem(String value) {
    final lower = value.toLowerCase();
    const stockOnlyKeywords = [
      'saus',
      'sambal',
      'chili',
      'mentai sauce',
      'kemasan',
      'plastik',
      'sumpit',
      'tusuk',
      'sendok',
      'garpu',
      'tisu',
      'cup',
      'mika',
      'box',
      'barang',
    ];
    return stockOnlyKeywords.any(lower.contains);
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final description = _descController.text.trim();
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

    if (_looksLikeStockOnlyItem(name) || _looksLikeStockOnlyItem(description)) {
      AppDialogs.showStatusDialog(
        context,
        isSuccess: false,
        title: 'Gunakan Menu Restock',
        message:
            'Saus, kemasan, dan barang operasional tidak memiliki harga jual. Tambahkan item tersebut dari halaman Restock.',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final repository = ref.read(productRepositoryProvider);
      final categories = await ref.read(categoriesProvider.future);
      final updated = await repository.updateProduct(
        widget.product.copyWith(
          name: name,
          categoryId: _categoryId(_selectedCategory, categories),
          categoryName: _categoryName(_selectedCategory, categories),
          description: description,
          price: price,
        ),
      );

      await AppNotificationService().createNotification(
        type: 'produk',
        title: 'Produk Diperbarui',
        message: '${updated.name} berhasil diperbarui.',
        sourceTable: 'produk',
        sourceId: updated.id,
      );

      ref.invalidate(productsProvider);
      ref.invalidate(categoriesProvider);
      ref.invalidate(productsByCategoryProvider);
      ref.invalidate(filteredProductsProvider);
      ref.invalidate(allStockItemsProvider);
      ref.invalidate(criticalStockItemsProvider);
      ref.invalidate(lowStockItemsProvider);

      if (mounted) {
        Navigator.pop(context, 'Produk berhasil diperbarui.');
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

  Future<void> _delete() async {
    setState(() => _isDeleting = true);
    try {
      final repository = ref.read(productRepositoryProvider);
      await repository.deleteProduct(widget.product.id);
      await AppNotificationService().createNotification(
        type: 'produk',
        title: 'Produk Dihapus',
        message: '${widget.product.name} berhasil dihapus dari daftar produk.',
        sourceTable: 'produk',
        sourceId: widget.product.id,
      );

      ref.invalidate(productsProvider);
      ref.invalidate(productsByCategoryProvider);
      ref.invalidate(filteredProductsProvider);
      ref.invalidate(allStockItemsProvider);
      ref.invalidate(criticalStockItemsProvider);
      ref.invalidate(lowStockItemsProvider);

      if (mounted) {
        Navigator.pop(context, 'Produk berhasil dihapus.');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDeleting = false);
        AppDialogs.showStatusDialog(
          context,
          isSuccess: false,
          title: 'Gagal Menghapus',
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
            Text(
              'Edit Produk',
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
            _buildTextField(controller: _nameController),
            SizedBox(height: 20.h),

            _buildLabel('Kategori Menu'),
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children:
                  categoryLabels.map((c) => _buildCategoryChip(c)).toList(),
            ),
            SizedBox(height: 20.h),

            // Jumlah/Isi Varian
            _buildLabel('Jumlah/Varian'),
            SizedBox(height: 8.h),
            _buildTextField(controller: _descController),
            SizedBox(height: 20.h),

            // Harga Jual
            _buildLabel('Harga Jual'),
            SizedBox(height: 8.h),
            _buildTextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 32.h),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting || _isDeleting ? null : _save,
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
                          'Simpan Perubahan',
                          style: GoogleFonts.lexend(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
              ),
            ),
            SizedBox(height: 12.h),

            // Delete Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _isSubmitting || _isDeleting ? null : _delete,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  side: const BorderSide(color: Color(0xFFB71C1C)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child:
                    _isDeleting
                        ? SizedBox(
                          width: 20.w,
                          height: 20.w,
                          child: const CircularProgressIndicator(
                            color: Color(0xFFB71C1C),
                            strokeWidth: 2,
                          ),
                        )
                        : Text(
                          'Hapus Produk',
                          style: GoogleFonts.lexend(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFB71C1C),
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
    required TextEditingController controller,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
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
      onTap: () => setState(() => _selectedCategory = label),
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
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF757575),
          ),
        ),
      ),
    );
  }
}
