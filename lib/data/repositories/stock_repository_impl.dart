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
      final response = await _stockService.getLowStockItems(threshold: 5);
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
        keterangan: damagedStock.notes,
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
      if (stockItemId != null) {
        final stock = await getStockItemById(stockItemId);
        final namaBahan = _mapNameToBahan(stock.name);
        final response = await _restockService.getRestockLogsByBahan(namaBahan);
        return response
            .map((json) => _mapToRestockHistory(json, stockItemId))
            .toList();
      }

      // If no stockItemId, return empty list or implement full history
      return [];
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
      // Implementation for getting damaged stock reports
      return [];
    } catch (e) {
      throw Exception('Gagal mengambil laporan stok rusak: ${e.toString()}');
    }
  }

  @override
  Future<List<StockItem>> getLowStockItems() async {
    try {
      final response = await _stockService.getLowStockItems(threshold: 10);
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
      minThreshold: 5,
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
    String stockId,
  ) {
    return RestockHistory(
      id: json['id'].toString(),
      stockItemId: stockId,
      stockItemName: _formatBahanName(json['nama_bahan'] as String),
      quantity: json['jumlah_tambah'] as int,
      unit: StockUnit.pack,
      restockDate: DateTime.parse(json['created_at'] as String),
      recordedBy: json['user_id'].toString(),
      recordedByName: json['users']['nama_lengkap'] as String,
      notes: null,
    );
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
