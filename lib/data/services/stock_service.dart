import 'supabase_service.dart';

/// Stock Service
///
/// Service untuk handle operasi stok bahan.
class StockService {
  final SupabaseService _supabaseService;

  StockService({required SupabaseService supabaseService})
    : _supabaseService = supabaseService;

  /// Get all stock items
  Future<List<Map<String, dynamic>>> getAllStocks() async {
    try {
      final response = await _supabaseService.client
          .from('stok_bahan')
          .select()
          .order('nama_bahan');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Get stock by bahan name
  Future<Map<String, dynamic>?> getStockByBahan(String namaBahan) async {
    try {
      final response =
          await _supabaseService.client
              .from('stok_bahan')
              .select()
              .eq('nama_bahan', namaBahan)
              .maybeSingle();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Create stock item when a new raw material/tool is introduced.
  Future<Map<String, dynamic>> createStock({
    required String namaBahan,
    int initialQuantity = 0,
    String? unit,
    String? category,
  }) async {
    try {
      final data = <String, dynamic>{
        'nama_bahan': namaBahan,
        'jumlah': initialQuantity,
      };
      if (unit != null) data['satuan'] = unit;
      if (category != null) data['kategori'] = category;

      final response =
          await _supabaseService.client
              .from('stok_bahan')
              .insert(data)
              .select()
              .single();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Ensure a stock row exists before restock/damage operations.
  Future<Map<String, dynamic>> ensureStockExists(
    String namaBahan, {
    int initialQuantity = 0,
    String? unit,
    String? category,
  }) async {
    try {
      final existing = await getStockByBahan(namaBahan);
      if (existing != null) {
        if (unit != null || category != null) {
          return await updateStockMetadata(
            namaBahan,
            unit: unit,
            category: category,
          );
        }
        return existing;
      }

      return await createStock(
        namaBahan: namaBahan,
        initialQuantity: initialQuantity,
        unit: unit,
        category: category,
      );
    } catch (e) {
      final existing = await getStockByBahan(namaBahan);
      if (existing != null) return existing;
      rethrow;
    }
  }

  /// Get stock by ID
  Future<Map<String, dynamic>?> getStockById(int stockId) async {
    try {
      final response =
          await _supabaseService.client
              .from('stok_bahan')
              .select()
              .eq('id', stockId)
              .maybeSingle();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Update stock quantity
  Future<Map<String, dynamic>> updateStockQuantity(
    String namaBahan,
    int newQuantity,
  ) async {
    try {
      final response =
          await _supabaseService.client
              .from('stok_bahan')
              .update({'jumlah': newQuantity})
              .eq('nama_bahan', namaBahan)
              .select()
              .single();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Update stock metadata used by restock and damaged-stock screens.
  Future<Map<String, dynamic>> updateStockMetadata(
    String namaBahan, {
    String? unit,
    String? category,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (unit != null) data['satuan'] = unit;
      if (category != null) data['kategori'] = category;

      if (data.isEmpty) {
        final existing = await getStockByBahan(namaBahan);
        if (existing == null) {
          throw Exception('Stok bahan $namaBahan tidak ditemukan');
        }
        return existing;
      }

      final response =
          await _supabaseService.client
              .from('stok_bahan')
              .update(data)
              .eq('nama_bahan', namaBahan)
              .select()
              .single();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Update stock item by row id. Used by owner stock item CRUD.
  Future<Map<String, dynamic>> updateStockById({
    required int id,
    required String namaBahan,
    required int quantity,
    String? unit,
    String? category,
  }) async {
    try {
      final data = <String, dynamic>{
        'nama_bahan': namaBahan,
        'jumlah': quantity,
      };
      if (unit != null) data['satuan'] = unit;
      if (category != null) data['kategori'] = category;

      final response =
          await _supabaseService.client
              .from('stok_bahan')
              .update(data)
              .eq('id', id)
              .select()
              .single();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Delete stock row by bahan name when its product has been removed.
  Future<void> deleteStockByBahan(String namaBahan) async {
    try {
      await _supabaseService.client
          .from('stok_bahan')
          .delete()
          .eq('nama_bahan', namaBahan);
    } catch (e) {
      rethrow;
    }
  }

  /// Decrease stock (untuk transaksi)
  Future<Map<String, dynamic>> decreaseStock(
    String namaBahan,
    int quantity,
  ) async {
    try {
      // Get current stock
      final currentStock = await getStockByBahan(namaBahan);
      if (currentStock == null) {
        throw Exception('Stok bahan $namaBahan tidak ditemukan');
      }

      final currentQuantity = currentStock['jumlah'] as int;
      if (currentQuantity < quantity) {
        throw Exception('Stok bahan $namaBahan tidak mencukupi');
      }

      // Update stock
      final newQuantity = currentQuantity - quantity;
      return await updateStockQuantity(namaBahan, newQuantity);
    } catch (e) {
      rethrow;
    }
  }

  /// Increase stock (untuk restock)
  Future<Map<String, dynamic>> increaseStock(
    String namaBahan,
    int quantity,
  ) async {
    try {
      // Get current stock
      final currentStock = await getStockByBahan(namaBahan);
      if (currentStock == null) {
        throw Exception('Stok bahan $namaBahan tidak ditemukan');
      }

      final currentQuantity = currentStock['jumlah'] as int;
      final newQuantity = currentQuantity + quantity;

      // Update stock
      return await updateStockQuantity(namaBahan, newQuantity);
    } catch (e) {
      rethrow;
    }
  }

  /// Get low stock items (jumlah < threshold)
  Future<List<Map<String, dynamic>>> getLowStockItems({
    int threshold = 10,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('stok_bahan')
          .select()
          .lt('jumlah', threshold)
          .order('jumlah');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Initialize stock for all bahan (jika belum ada)
  Future<void> initializeStocks() async {
    try {
      final bahans = [
        'ayam_ori',
        'ayam_udang',
        'smokebeef',
        'keju',
        'nori',
        'lumpia',
      ];

      for (final bahan in bahans) {
        final existing = await getStockByBahan(bahan);
        if (existing == null) {
          await _supabaseService.client.from('stok_bahan').insert({
            'nama_bahan': bahan,
            'jumlah': 0,
          });
        }
      }
    } catch (e) {
      rethrow;
    }
  }
}
