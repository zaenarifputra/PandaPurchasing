import 'stock_repository.dart';
import '../../models/stock_model.dart';
import '../services/stock_service.dart';
import '../services/restock_service.dart';
import '../services/damaged_stock_service.dart';

/// Stock Repository Implementation
///
/// Implementasi dari StockRepository interface dengan Supabase.
class StockRepositoryImpl implements StockRepository {
  final StockService _stockService;
  final RestockService _restockService;
  final DamagedStockService _damagedStockService;

  StockRepositoryImpl({
    required StockService stockService,
    required RestockService restockService,
    required DamagedStockService damagedStockService,
  }) : _stockService = stockService,
       _restockService = restockService,
       _damagedStockService = damagedStockService;

  @override
  Future<List<StockItem>> getStockItems() async {
    try {
      final response = await _stockService.getAllStocks();
      return response.map((json) => _mapToStockItem(json)).toList();
    } catch (e) {
      throw Exception('Gagal mengambil data stok: ${e.toString()}');
    }
  }

  @override
  Future<StockItem> getStockItemById(String stockId) async {
    try {
      final id = int.parse(stockId);
      final response = await _stockService.getStockById(id);
      if (response == null) throw Exception('Stok tidak ditemukan');
      return _mapToStockItem(response);
    } catch (e) {
      throw Exception('Gagal mengambil stok: ${e.toString()}');
    }
  }

  @override
  Future<void> updateStockQuantity(String id, int quantity) async {
    try {
      final stock = await getStockItemById(id);
      final namaBahan = _mapNameToBahan(stock.name);
      await _stockService.updateStockQuantity(namaBahan, quantity);
    } catch (e) {
      throw Exception('Gagal update stok: ${e.toString()}');
    }
  }

  @override
  Future<List<StockItem>> getCriticalStockItems() async {
    try {
      final response = await _stockService.getLowStockItems(threshold: 20);
      return response.map((json) => _mapToStockItem(json)).toList();
    } catch (e) {
      throw Exception('Gagal mengambil stok kritis: ${e.toString()}');
    }
  }

  @override
  Future<StockItem> createStockItem(StockItem stockItem) async {
    try {
      // Implementation for creating stock item
      throw UnimplementedError('createStockItem not yet implemented');
    } catch (e) {
      throw Exception('Gagal membuat stok: ${e.toString()}');
    }
  }

  @override
  Future<StockItem> updateStockItem(StockItem stockItem) async {
    try {
      final namaBahan = _mapNameToBahan(stockItem.name);
      final response = await _stockService.updateStockQuantity(
        namaBahan,
        stockItem.currentQuantity,
      );
      return _mapToStockItem(response);
    } catch (e) {
      throw Exception('Gagal update stok: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteStockItem(String id) async {
    try {
      // Implementation for deleting stock item
      throw UnimplementedError('deleteStockItem not yet implemented');
    } catch (e) {
      throw Exception('Gagal menghapus stok: ${e.toString()}');
    }
  }

  @override
  Future<RestockHistory> addRestock(RestockHistory restock) async {
    try {
      final stock = await getStockItemById(restock.stockItemId);
      final namaBahan = _mapNameToBahan(stock.name);

      final response = await _restockService.addRestock(
        userId: restock.recordedBy,
        namaBahan: namaBahan,
        jumlahTambah: restock.quantity,
      );

      return RestockHistory(
        id: response['id'].toString(),
        stockItemId: restock.stockItemId,
        stockItemName: stock.name,
        quantity: restock.quantity,
        unit: stock.unit,
        restockDate: DateTime.now(),
        recordedBy: restock.recordedBy,
        recordedByName: restock.recordedByName,
        notes: restock.notes,
      );
    } catch (e) {
      throw Exception('Gagal menambah restock: ${e.toString()}');
    }
  }

  @override
  Future<DamagedStock> addDamagedStock(DamagedStock damagedStock) async {
    try {
      final stock = await getStockItemById(damagedStock.stockItemId);
      final namaBahan = _mapNameToBahan(stock.name);

      final response = await _damagedStockService.addDamagedStock(
        userId: damagedStock.reportedBy,
        namaBahan: namaBahan,
        jumlahRusak: damagedStock.quantity,
        keterangan: _formatDamageNotes(damagedStock),
      );

      return DamagedStock(
        id: response['id'].toString(),
        stockItemId: damagedStock.stockItemId,
        stockItemName: stock.name,
        quantity: damagedStock.quantity,
        unit: stock.unit,
        category: damagedStock.category,
        reportDate: DateTime.now(),
        reportedBy: damagedStock.reportedBy,
        reportedByName: damagedStock.reportedByName,
        notes: damagedStock.notes,
      );
    } catch (e) {
      throw Exception('Gagal menambah stok rusak: ${e.toString()}');
    }
  }

  @override
  Future<List<RestockHistory>> getRestockHistory({
    DateTime? startDate,
    DateTime? endDate,
    String? stockItemId,
  }) async {
    try {
      List<Map<String, dynamic>> response;

      if (stockItemId != null) {
        final stock = await getStockItemById(stockItemId);
        final namaBahan = _mapNameToBahan(stock.name);
        response = await _restockService.getRestockLogsByBahan(namaBahan);
      } else if (startDate != null && endDate != null) {
        response = await _restockService.getRestockLogsByDateRange(
          startDate: startDate,
          endDate: endDate,
        );
      } else {
        response = await _restockService.getAllRestockLogs();
      }

      return response
          .map((json) => _mapToRestockHistory(json, stockItemId))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil riwayat restock: ${e.toString()}');
    }
  }

  @override
  Future<List<DamagedStock>> getDamagedStockReports({
    DateTime? startDate,
    DateTime? endDate,
    DamageCategory? category,
  }) async {
    try {
      final response =
          startDate != null && endDate != null
              ? await _damagedStockService.getDamagedStockLogsByDateRange(
                startDate: startDate,
                endDate: endDate,
              )
              : await _damagedStockService.getAllDamagedStockLogs();

      final reports = response.map(_mapToDamagedStock).toList();
      if (category == null) return reports;

      return reports.where((report) => report.category == category).toList();
    } catch (e) {
      throw Exception('Gagal mengambil laporan stok rusak: ${e.toString()}');
    }
  }

  @override
  Future<List<StockItem>> getLowStockItems() async {
    try {
      final response = await _stockService.getLowStockItems(threshold: 20);
      return response.map((json) => _mapToStockItem(json)).toList();
    } catch (e) {
      throw Exception('Gagal mengambil stok menipis: ${e.toString()}');
    }
  }

  // Helper methods
  StockItem _mapToStockItem(Map<String, dynamic> json) {
    final namaBahan = json['nama_bahan'] as String;
    final jumlah = json['jumlah'] as int;

    return StockItem(
      id: json['id'].toString(),
      name: _formatBahanName(namaBahan),
      currentQuantity: jumlah,
      minThreshold: 20,
      maxThreshold: 50,
      unit: StockUnit.pack,
      category: 'Bahan Baku',
      lastRestockDate:
          json['updated_at'] != null
              ? DateTime.parse(json['updated_at'] as String)
              : null,
      createdAt:
          json['updated_at'] != null
              ? DateTime.parse(json['updated_at'] as String)
              : null,
      updatedAt:
          json['updated_at'] != null
              ? DateTime.parse(json['updated_at'] as String)
              : null,
    );
  }

  RestockHistory _mapToRestockHistory(
    Map<String, dynamic> json,
    String? stockId,
  ) {
    final users = json['users'] as Map<String, dynamic>?;

    return RestockHistory(
      id: json['id'].toString(),
      stockItemId: stockId ?? json['nama_bahan'].toString(),
      stockItemName: _formatBahanName(json['nama_bahan'] as String),
      quantity: json['jumlah_tambah'] as int,
      unit: StockUnit.pack,
      restockDate: DateTime.parse(json['created_at'] as String),
      recordedBy: json['user_id'].toString(),
      recordedByName:
          users?['nama_lengkap']?.toString() ??
          users?['username']?.toString() ??
          'Unknown',
      notes: null,
    );
  }

  DamagedStock _mapToDamagedStock(Map<String, dynamic> json) {
    final users = json['users'] as Map<String, dynamic>?;
    final notes = json['keterangan']?.toString();
    final namaBahan = json['nama_bahan'] as String;

    return DamagedStock(
      id: json['id'].toString(),
      stockItemId: namaBahan,
      stockItemName: _formatBahanName(namaBahan),
      quantity: json['jumlah_rusak'] as int,
      unit: StockUnit.pack,
      category: _mapDamageCategory(notes),
      reportDate: DateTime.parse(json['created_at'] as String),
      reportedBy: json['user_id'].toString(),
      reportedByName:
          users?['nama_lengkap']?.toString() ??
          users?['username']?.toString() ??
          'Unknown',
      notes: notes,
    );
  }

  DamageCategory _mapDamageCategory(String? notes) {
    final value = notes?.toLowerCase() ?? '';

    if (value.contains('kadaluarsa') || value.contains('expired')) {
      return DamageCategory.kadaluarsa;
    }
    if (value.contains('pecah')) return DamageCategory.pecah;
    if (value.contains('tumpah')) return DamageCategory.tumpah;
    if (value.contains('rusak')) return DamageCategory.rusak;

    return DamageCategory.lainnya;
  }

  String? _formatDamageNotes(DamagedStock damagedStock) {
    final notes = damagedStock.notes?.trim();
    final category = damagedStock.category.displayName;

    if (notes == null || notes.isEmpty) return category;
    if (notes.toLowerCase().contains(category.toLowerCase())) return notes;

    return '$category: $notes';
  }

  String _formatBahanName(String namaBahan) {
    switch (namaBahan) {
      case 'ayam_ori':
        return 'Ayam Original';
      case 'ayam_udang':
        return 'Ayam Udang';
      case 'smokebeef':
        return 'Smokebeef';
      case 'keju':
        return 'Keju';
      case 'nori':
        return 'Nori';
      case 'lumpia':
        return 'Lumpia';
      default:
        return namaBahan;
    }
  }

  String _mapNameToBahan(String name) {
    switch (name) {
      case 'Ayam Original':
        return 'ayam_ori';
      case 'Ayam Udang':
        return 'ayam_udang';
      case 'Smokebeef':
        return 'smokebeef';
      case 'Keju':
        return 'keju';
      case 'Nori':
        return 'nori';
      case 'Lumpia':
        return 'lumpia';
      default:
        return name.toLowerCase().replaceAll(' ', '_');
    }
  }
}
