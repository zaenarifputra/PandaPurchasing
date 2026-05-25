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
      // Custom stock items are allowed, so create the row on first restock.
      final currentStock = await _stockService.ensureStockExists(namaBahan);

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

  /// Edit an existing restock log and adjust current stock by the delta.
  Future<Map<String, dynamic>> updateRestock({
    required int restockId,
    required int jumlahTambah,
  }) async {
    try {
      if (jumlahTambah <= 0) {
        throw Exception('Jumlah restock harus lebih dari 0');
      }

      final currentLog =
          await _supabaseService.client
              .from('restock_log')
              .select()
              .eq('id', restockId)
              .maybeSingle();
      if (currentLog == null) {
        throw Exception('Riwayat restock tidak ditemukan');
      }

      final namaBahan = currentLog['nama_bahan'] as String;
      final oldQuantity = currentLog['jumlah_tambah'] as int;
      final stokSebelumLog = currentLog['stok_sebelum'] as int;
      final delta = jumlahTambah - oldQuantity;

      final currentStock = await _stockService.getStockByBahan(namaBahan);
      if (currentStock == null) {
        throw Exception('Stok bahan $namaBahan tidak ditemukan');
      }

      final currentQuantity = currentStock['jumlah'] as int;
      final newStockQuantity = currentQuantity + delta;
      if (newStockQuantity < 0) {
        throw Exception(
          'Stok tidak cukup untuk mengurangi riwayat restock ini',
        );
      }

      final updatedLog =
          await _supabaseService.client
              .from('restock_log')
              .update({
                'jumlah_tambah': jumlahTambah,
                'stok_sesudah': stokSebelumLog + jumlahTambah,
              })
              .eq('id', restockId)
              .select('*, users(username, nama_lengkap)')
              .single();

      await _stockService.updateStockQuantity(namaBahan, newStockQuantity);

      return updatedLog;
    } catch (e) {
      rethrow;
    }
  }

  /// Delete only the restock history row.
  ///
  /// This is used for housekeeping so the history table does not keep growing.
  /// Stock quantity must stay unchanged because the restock has already been
  /// applied when the log was created.
  Future<void> deleteRestock({required int restockId}) async {
    try {
      final currentLog =
          await _supabaseService.client
              .from('restock_log')
              .select('id')
              .eq('id', restockId)
              .maybeSingle();
      if (currentLog == null) {
        throw Exception('Riwayat restock tidak ditemukan');
      }

      await _supabaseService.client
          .from('restock_log')
          .delete()
          .eq('id', restockId);
    } catch (e) {
      rethrow;
    }
  }

  /// Get all restock logs
  Future<List<Map<String, dynamic>>> getAllRestockLogs() async {
    try {
      final response = await _supabaseService.client
          .from('restock_log')
          .select('*, users(username, nama_lengkap)')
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
          .select('*, users(username, nama_lengkap)')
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
          .select('*, users(username, nama_lengkap)')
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
          .select('*, users(username, nama_lengkap)')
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
              .select('*, users(username, nama_lengkap)')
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
