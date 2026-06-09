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
      final namaBahan = _mapNameToBahan(stockItem.name);
      final response = await _stockService.ensureStockExists(
        namaBahan,
        initialQuantity: stockItem.currentQuantity,
        unit: stockItem.unit.displayName,
        category: stockItem.category,
      );
      return _mapToStockItem(response);
    } catch (e) {
      throw Exception('Gagal membuat stok: ${e.toString()}');
    }
  }

  @override
  Future<StockItem> updateStockItem(StockItem stockItem) async {
    try {
      final stockId = int.tryParse(stockItem.id);
      final namaBahan = _mapNameToBahan(stockItem.name);
      final response =
          stockId != null && stockId > 0
              ? await _stockService.updateStockById(
                id: stockId,
                namaBahan: namaBahan,
                quantity: stockItem.currentQuantity,
                unit: stockItem.unit.displayName,
                category: stockItem.category,
              )
              : await _stockService.updateStockQuantity(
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
      final stock = await getStockItemById(id);
      final namaBahan = _mapNameToBahan(stock.name);
      await _stockService.deleteStockByBahan(namaBahan);
    } catch (e) {
      throw Exception('Gagal menghapus stok: ${e.toString()}');
    }
  }

  @override
  Future<RestockHistory> addRestock(RestockHistory restock) async {
    try {
      final stock = await _resolveRestockStockItem(restock);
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
  Future<RestockHistory> updateRestock(RestockHistory restock) async {
    try {
      final response = await _restockService.updateRestock(
        restockId: int.parse(restock.id),
        jumlahTambah: restock.quantity,
      );
      final stockMetadata = await _stockService.getStockByBahan(
        response['nama_bahan'] as String,
      );
      return _mapToRestockHistory(response, restock.stockItemId, stockMetadata);
    } catch (e) {
      throw Exception('Gagal mengedit restock: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteRestock(String restockId) async {
    try {
      await _restockService.deleteRestock(restockId: int.parse(restockId));
    } catch (e) {
      throw Exception('Gagal menghapus restock: ${e.toString()}');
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
  Future<void> deleteDamagedStock(String damagedStockId) async {
    try {
      await _damagedStockService.deleteDamagedStockLog(
        damagedId: int.parse(damagedStockId),
      );
    } catch (e) {
      throw Exception('Gagal menghapus riwayat stok rusak: ${e.toString()}');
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

      final stocks = await _stockService.getAllStocks();
      final stockByName = {
        for (final stock in stocks) stock['nama_bahan'] as String: stock,
      };

      return response.map((json) {
        final namaBahan = json['nama_bahan'] as String;
        return _mapToRestockHistory(json, stockItemId, stockByName[namaBahan]);
      }).toList();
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

      final stocks = await _stockService.getAllStocks();
      final stockByName = {
        for (final stock in stocks) stock['nama_bahan'] as String: stock,
      };
      final reports =
          response.map((json) {
            final namaBahan = json['nama_bahan'] as String;
            return _mapToDamagedStock(json, stockByName[namaBahan]);
          }).toList();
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
  Future<StockItem> _resolveRestockStockItem(RestockHistory restock) async {
    final stockId = int.tryParse(restock.stockItemId);
    if (stockId != null && stockId > 0) {
      final response = await _stockService.getStockById(stockId);
      if (response != null) return _mapToStockItem(response);
    }

    final namaBahan = _mapNameToBahan(restock.stockItemName);
    final response = await _stockService.ensureStockExists(
      namaBahan,
      unit: restock.unit.displayName,
    );
    return _mapToStockItem(response);
  }

  StockItem _mapToStockItem(Map<String, dynamic> json) {
    final namaBahan = json['nama_bahan'] as String;
    final jumlah = json['jumlah'] as int;
    final unit =
        _stockUnitFromDb(json['satuan']?.toString()) ??
        _inferStockUnit(namaBahan);

    return StockItem(
      id: json['id'].toString(),
      name: _formatBahanName(namaBahan),
      currentQuantity: jumlah,
      minThreshold: 20,
      maxThreshold: 50,
      unit: unit,
      category: json['kategori']?.toString() ?? _inferStockCategory(namaBahan),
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
    Map<String, dynamic>? stockMetadata,
  ) {
    final users = json['users'] as Map<String, dynamic>?;
    final namaBahan = json['nama_bahan'] as String;

    return RestockHistory(
      id: json['id'].toString(),
      stockItemId: stockId ?? namaBahan,
      stockItemName: _formatBahanName(namaBahan),
      quantity: json['jumlah_tambah'] as int,
      unit:
          _stockUnitFromDb(stockMetadata?['satuan']?.toString()) ??
          _inferStockUnit(namaBahan),
      restockDate: DateTime.parse(json['created_at'] as String),
      recordedBy: json['user_id'].toString(),
      recordedByName:
          users?['nama_lengkap']?.toString() ??
          users?['username']?.toString() ??
          'Unknown',
      notes: null,
    );
  }

  DamagedStock _mapToDamagedStock(
    Map<String, dynamic> json,
    Map<String, dynamic>? stockMetadata,
  ) {
    final users = json['users'] as Map<String, dynamic>?;
    final notes = json['keterangan']?.toString();
    final namaBahan = json['nama_bahan'] as String;

    return DamagedStock(
      id: json['id'].toString(),
      stockItemId: namaBahan,
      stockItemName: _formatBahanName(namaBahan),
      quantity: json['jumlah_rusak'] as int,
      unit:
          _stockUnitFromDb(stockMetadata?['satuan']?.toString()) ??
          _inferStockUnit(namaBahan),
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
        return _titleCaseWords(namaBahan.replaceAll('_', ' '));
    }
  }

  String _mapNameToBahan(String name) {
    final normalizedName = name.trim();
    switch (normalizedName) {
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
        return normalizedName
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
            .replaceAll(RegExp(r'_+'), '_')
            .replaceAll(RegExp(r'^_|_$'), '');
    }
  }

  String _inferStockCategory(String namaBahan) {
    final value = namaBahan.toLowerCase().replaceAll('_', ' ');

    // Operational supplies are Barang, even when their names include food words.
    const supplyKeywords = [
      'kemasan',
      'sumpit',
      'chopstick',
      'tusuk sate',
      'tusukan',
      'skewer',
      'sendok',
      'garpu',
      'sedotan',
      'cup',
      'gelas',
      'mika',
      'box',
      'dus',
      'kotak',
      'paper bag',
      'kantong',
      'plastik',
      'tisu',
      'tissue',
      'stiker',
      'label',
      'piring',
      'mangkuk',
      'tutup',
      'kertas',
      'napkin',
      'sarung tangan',
      'aluminium',
      'wrap',
      'foil',
    ];

    if (supplyKeywords.any((keyword) => value.contains(keyword))) {
      return 'Barang';
    }

    const sauceKeywords = [
      'saus',
      'sambal',
      'chili',
      'cabe',
      'mayones',
      'mayo',
    ];
    if (sauceKeywords.any((keyword) => value.contains(keyword))) {
      return 'Saus';
    }

    const makananKeywords = [
      'ayam',
      'udang',
      'smokebeef',
      'smoke beef',
      'keju',
      'nori',
      'lumpia',
      'tepung',
      'gula',
      'garam',
      'minyak',
      'mentega',
      'bumbu',
      'rempah',
      'bawang',
      'cabai',
      'lada',
      'kecap',
      'daging',
      'ikan',
      'sayur',
      'telur',
      'susu',
      'cream',
      'krim',
      'tomat',
      'wortel',
      'kentang',
    ];

    if (makananKeywords.any((keyword) => value.contains(keyword))) {
      return 'Dimsum';
    }

    // Operational / supply keywords -> Barang
    const barangKeywords = [
      'sumpit',
      'sendok',
      'garpu',
      'sedotan',
      'cup',
      'gelas',
      'mika',
      'box',
      'dus',
      'kotak',
      'paper bag',
      'kantong',
      'plastik',
      'tisu',
      'tissue',
      'stiker',
      'label',
      'piring',
      'mangkuk',
      'tutup',
      'kertas',
      'napkin',
      'sarung tangan',
      'aluminium',
      'wrap',
      'foil',
    ];

    if (barangKeywords.any((keyword) => value.contains(keyword))) {
      return 'Barang';
    }

    // Default: classify original 6 bahan as Dimsum, others as Barang.
    const originalBahan = [
      'ayam_ori',
      'ayam_udang',
      'smokebeef',
      'keju',
      'nori',
      'lumpia',
    ];
    if (originalBahan.contains(namaBahan)) {
      return 'Dimsum';
    }

    return 'Barang';
  }

  StockUnit? _stockUnitFromDb(String? value) {
    switch (value?.toLowerCase()) {
      case 'kg':
        return StockUnit.kg;
      case 'pcs':
        return StockUnit.pcs;
      case 'liter':
        return StockUnit.liter;
      case 'botol':
        return StockUnit.botol;
      case 'pack':
        return StockUnit.pack;
      default:
        return null;
    }
  }

  StockUnit _inferStockUnit(String namaBahan) {
    final value = namaBahan.toLowerCase().replaceAll('_', ' ');

    const pcsIngredientKeywords = [
      'ayam ori',
      'ayam original',
      'ayam udang',
      'smokebeef',
      'smoke beef',
      'keju',
      'nori',
      'lumpia',
    ];
    if (pcsIngredientKeywords.any((keyword) => value.contains(keyword))) {
      return StockUnit.pcs;
    }

    final pcsKeywords = [
      'kemasan',
      'sumpit',
      'chopstick',
      'tusuk sate',
      'tusukan',
      'skewer',
      'sendok',
      'garpu',
      'sedotan',
      'cup',
      'gelas',
      'mika',
      'box',
      'dus',
      'kotak',
      'paper bag',
      'kantong',
      'plastik',
      'tisu',
      'tissue',
      'stiker',
      'label',
      'piring',
      'mangkuk',
      'tutup',
    ];
    if (pcsKeywords.any((keyword) => value.contains(keyword))) {
      return StockUnit.pcs;
    }

    final bottleKeywords = [
      'saus',
      'sambal',
      'chili',
      'mayones',
      'mayo',
      'botol',
      'minyak',
    ];
    if (bottleKeywords.any((keyword) => value.contains(keyword))) {
      return StockUnit.botol;
    }

    final literKeywords = ['liter', 'kuah', 'air'];
    if (literKeywords.any((keyword) => value.contains(keyword))) {
      return StockUnit.liter;
    }

    final kgKeywords = ['kg', 'tepung', 'gula', 'garam'];
    if (kgKeywords.any((keyword) => value.contains(keyword))) {
      return StockUnit.kg;
    }

    return StockUnit.pcs;
  }

  String _titleCaseWords(String value) {
    return value
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }
}
