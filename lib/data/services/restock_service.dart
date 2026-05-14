import 'supabase_service.dart';
import 'stock_service.dart';

/// Restock Service
///
/// Service untuk handle operasi restock (penambahan stok).
class RestockService {
  final SupabaseService _supabaseService;
  final StockService _stockService;

  RestockService({
    required SupabaseService supabaseService,
    required StockService stockService,
  }) : _supabaseService = supabaseService,
       _stockService = stockService;

  /// Add restock (Owner only)
  Future<Map<String, dynamic>> addRestock({
    required String userId,
    required String namaBahan,
    required int jumlahTambah,
  }) async {
    try {
      // Get current stock
      final currentStock = await _stockService.getStockByBahan(namaBahan);
      if (currentStock == null) {
        throw Exception('Stok bahan $namaBahan tidak ditemukan');
      }

      final stokSebelum = currentStock['jumlah'] as int;
      final stokSesudah = stokSebelum + jumlahTambah;

      // Insert restock log
      final restockLog =
          await _supabaseService.client
              .from('restock_log')
              .insert({
                'user_id': userId,
                'nama_bahan': namaBahan,
                'jumlah_tambah': jumlahTambah,
                'stok_sebelum': stokSebelum,
                'stok_sesudah': stokSesudah,
              })
              .select()
              .single();

      // Update stock
      await _stockService.updateStockQuantity(namaBahan, stokSesudah);

      return restockLog;
    } catch (e) {
      rethrow;
    }
  }

  /// Get all restock logs
  Future<List<Map<String, dynamic>>> getAllRestockLogs() async {
    try {
      final response = await _supabaseService.client
          .from('restock_log')
          .select('*, users!inner(username, nama_lengkap)')
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Get restock logs by user
  Future<List<Map<String, dynamic>>> getRestockLogsByUser(String userId) async {
    try {
      final response = await _supabaseService.client
          .from('restock_log')
          .select('*, users!inner(username, nama_lengkap)')
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Get restock logs by bahan
  Future<List<Map<String, dynamic>>> getRestockLogsByBahan(
    String namaBahan,
  ) async {
    try {
      final response = await _supabaseService.client
          .from('restock_log')
          .select('*, users!inner(username, nama_lengkap)')
          .eq('nama_bahan', namaBahan)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Get restock logs by date range
  Future<List<Map<String, dynamic>>> getRestockLogsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('restock_log')
          .select('*, users!inner(username, nama_lengkap)')
          .gte('created_at', startDate.toIso8601String())
          .lte('created_at', endDate.toIso8601String())
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Get restock log by ID
  Future<Map<String, dynamic>?> getRestockLogById(int restockId) async {
    try {
      final response =
          await _supabaseService.client
              .from('restock_log')
              .select('*, users!inner(username, nama_lengkap)')
              .eq('id', restockId)
              .maybeSingle();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get total restock by bahan
  Future<int> getTotalRestockByBahan(String namaBahan) async {
    try {
      final response = await _supabaseService.client
          .from('restock_log')
          .select('jumlah_tambah')
          .eq('nama_bahan', namaBahan);

      int total = 0;
      for (final item in response) {
        total += item['jumlah_tambah'] as int;
      }
      return total;
    } catch (e) {
      rethrow;
    }
  }
}
