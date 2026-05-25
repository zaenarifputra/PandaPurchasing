import 'supabase_service.dart';
import 'stock_service.dart';

/// Damaged Stock Service
///
/// Service untuk handle operasi stok rusak.
class DamagedStockService {
  final SupabaseService _supabaseService;
  final StockService _stockService;

  DamagedStockService({
    required SupabaseService supabaseService,
    required StockService stockService,
  }) : _supabaseService = supabaseService,
       _stockService = stockService;

  /// Add damaged stock (Owner only)
  Future<Map<String, dynamic>> addDamagedStock({
    required String userId,
    required String namaBahan,
    required int jumlahRusak,
    String? keterangan,
  }) async {
    try {
      // Get current stock
      final currentStock = await _stockService.getStockByBahan(namaBahan);
      if (currentStock == null) {
        throw Exception('Stok bahan $namaBahan tidak ditemukan');
      }

      final stokSebelum = currentStock['jumlah'] as int;
      if (stokSebelum < jumlahRusak) {
        throw Exception('Stok tidak mencukupi untuk dikurangi');
      }

      final stokSesudah = stokSebelum - jumlahRusak;

      // Insert damaged stock log
      final damagedLog =
          await _supabaseService.client
              .from('stok_rusak')
              .insert({
                'user_id': userId,
                'nama_bahan': namaBahan,
                'jumlah_rusak': jumlahRusak,
                'stok_sebelum': stokSebelum,
                'stok_sesudah': stokSesudah,
                'keterangan': keterangan,
              })
              .select()
              .single();

      // Update stock
      await _stockService.updateStockQuantity(namaBahan, stokSesudah);

      return damagedLog;
    } catch (e) {
      rethrow;
    }
  }

  /// Get all damaged stock logs
  Future<List<Map<String, dynamic>>> getAllDamagedStockLogs() async {
    try {
      final response = await _supabaseService.client
          .from('stok_rusak')
          .select('*, users(username, nama_lengkap)')
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Get damaged stock logs by user
  Future<List<Map<String, dynamic>>> getDamagedStockLogsByUser(
    String userId,
  ) async {
    try {
      final response = await _supabaseService.client
          .from('stok_rusak')
          .select('*, users(username, nama_lengkap)')
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Get damaged stock logs by bahan
  Future<List<Map<String, dynamic>>> getDamagedStockLogsByBahan(
    String namaBahan,
  ) async {
    try {
      final response = await _supabaseService.client
          .from('stok_rusak')
          .select('*, users(username, nama_lengkap)')
          .eq('nama_bahan', namaBahan)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Get damaged stock logs by date range
  Future<List<Map<String, dynamic>>> getDamagedStockLogsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('stok_rusak')
          .select('*, users(username, nama_lengkap)')
          .gte('created_at', startDate.toIso8601String())
          .lte('created_at', endDate.toIso8601String())
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Get damaged stock log by ID
  Future<Map<String, dynamic>?> getDamagedStockLogById(int damagedId) async {
    try {
      final response =
          await _supabaseService.client
              .from('stok_rusak')
              .select('*, users(username, nama_lengkap)')
              .eq('id', damagedId)
              .maybeSingle();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Delete only the damaged-stock history row.
  ///
  /// This is housekeeping for the history table. Stock has already been
  /// reduced when the report was created, so deleting the row must not change
  /// current stock quantity.
  Future<void> deleteDamagedStockLog({required int damagedId}) async {
    try {
      final currentLog =
          await _supabaseService.client
              .from('stok_rusak')
              .select('id')
              .eq('id', damagedId)
              .maybeSingle();
      if (currentLog == null) {
        throw Exception('Riwayat stok rusak tidak ditemukan');
      }

      await _supabaseService.client
          .from('stok_rusak')
          .delete()
          .eq('id', damagedId);
    } catch (e) {
      rethrow;
    }
  }

  /// Get total damaged stock by bahan
  Future<int> getTotalDamagedByBahan(String namaBahan) async {
    try {
      final response = await _supabaseService.client
          .from('stok_rusak')
          .select('jumlah_rusak')
          .eq('nama_bahan', namaBahan);

      int total = 0;
      for (final item in response) {
        total += item['jumlah_rusak'] as int;
      }
      return total;
    } catch (e) {
      rethrow;
    }
  }
}
