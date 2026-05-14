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
