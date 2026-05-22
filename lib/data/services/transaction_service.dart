import 'supabase_service.dart';
import 'stock_service.dart';

/// Transaction Service
///
/// Service untuk handle operasi transaksi penjualan.
class TransactionService {
  final SupabaseService _supabaseService;
  final StockService _stockService;

  TransactionService({
    required SupabaseService supabaseService,
    required StockService stockService,
  }) : _supabaseService = supabaseService,
       _stockService = stockService;

  /// Create transaction via RPC (atomic — stok + transaksi dalam 1 operasi)
  ///
  /// Memanggil fungsi `buat_transaksi` di Supabase yang menangani:
  /// - Validasi stok
  /// - Pengurangan stok otomatis
  /// - Insert transaksi + detail_transaksi + detail_mix
  /// Semua dalam satu transaksi database (atomic).
  Future<Map<String, dynamic>> createTransactionViaRpc({
    required String userId,
    required List<Map<String, dynamic>> items,
    String metodePembayaran = 'tunai',
  }) async {
    try {
      final response = await _supabaseService.client.rpc(
        'buat_transaksi',
        params: {
          'p_user_id': userId,
          'p_items': items,
          'p_metode_pembayaran': metodePembayaran,
        },
      );

      // RPC returns JSONB
      if (response is Map<String, dynamic>) {
        return response;
      }

      // Jika response bukan Map, wrap dalam Map
      return {'status': 'success', 'data': response};
    } catch (e) {
      // Parse error message dari PostgreSQL/RPC
      final errorMessage = e.toString();

      if (errorMessage.contains('Stok') &&
          errorMessage.contains('tidak mencukupi')) {
        // Extract stock error detail
        rethrow;
      }
      if (errorMessage.contains('Produk tidak ditemukan')) {
        throw Exception('Produk tidak ditemukan di database');
      }
      if (errorMessage.contains('User tidak valid')) {
        throw Exception('User tidak valid atau tidak aktif');
      }
      if (errorMessage.contains('Mix harus terdiri')) {
        throw Exception('Mix harus terdiri dari tepat 4 bahan berbeda');
      }

      rethrow;
    }
  }

  /// Create new transaction (legacy manual insert — kept for fallback)
  Future<Map<String, dynamic>> createTransaction({
    required String userId,
    required int totalHarga,
    required List<Map<String, dynamic>> items,
    String metodePembayaran = 'tunai',
  }) async {
    try {
      // 1. Create transaction
      final transaction =
          await _supabaseService.client
              .from('transaksi')
              .insert({
                'user_id': userId,
                'total_harga': totalHarga,
                'status': 'aktif',
                'metode_pembayaran': metodePembayaran,
              })
              .select()
              .single();

      final transaksiId = transaction['id'] as int;

      // 2. Insert transaction details
      for (final item in items) {
        final produkId = item['produk_id'] as int;
        final qty = item['qty'] as int;
        final hargaSatuan = item['harga_satuan'] as int;
        final subtotal = item['subtotal'] as int;
        final selectedBahan = item['selected_bahan'] as List<String>?;

        // Insert detail transaksi
        final detailTransaksi =
            await _supabaseService.client
                .from('detail_transaksi')
                .insert({
                  'transaksi_id': transaksiId,
                  'produk_id': produkId,
                  'qty': qty,
                  'harga_satuan': hargaSatuan,
                  'subtotal': subtotal,
                })
                .select()
                .single();

        final detailTransaksiId = detailTransaksi['id'] as int;

        // 3. If mix product, insert detail_mix and decrease stock
        if (selectedBahan != null && selectedBahan.isNotEmpty) {
          for (final bahan in selectedBahan) {
            // Insert detail_mix
            await _supabaseService.client.from('detail_mix').insert({
              'detail_transaksi_id': detailTransaksiId,
              'nama_bahan': bahan,
            });

            // Decrease stock for each bahan (qty * portion per item)
            await _stockService.decreaseStock(bahan, qty);
          }
        }
      }

      return transaction;
    } catch (e) {
      rethrow;
    }
  }

  /// Get all transactions
  Future<List<Map<String, dynamic>>> getAllTransactions() async {
    try {
      final response = await _supabaseService.client
          .from('transaksi')
          .select(
            '*, users!inner(username, nama_lengkap), detail_transaksi(*, produk(*))',
          )
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Get transaction by ID with details
  Future<Map<String, dynamic>?> getTransactionById(int transaksiId) async {
    try {
      final transaction =
          await _supabaseService.client
              .from('transaksi')
              .select('*, users!inner(username, nama_lengkap)')
              .eq('id', transaksiId)
              .maybeSingle();

      if (transaction == null) return null;

      // Get transaction details
      final details = await _supabaseService.client
          .from('detail_transaksi')
          .select('*, produk!inner(*)')
          .eq('transaksi_id', transaksiId);

      // Get mix details for each detail
      for (final detail in details) {
        final detailId = detail['id'] as int;
        final mixDetails = await _supabaseService.client
            .from('detail_mix')
            .select()
            .eq('detail_transaksi_id', detailId);
        detail['mix_details'] = mixDetails;
      }

      transaction['details'] = details;
      return transaction;
    } catch (e) {
      rethrow;
    }
  }

  /// Get transactions by user
  Future<List<Map<String, dynamic>>> getTransactionsByUser(
    String userId,
  ) async {
    try {
      final response = await _supabaseService.client
          .from('transaksi')
          .select(
            '*, users!inner(username, nama_lengkap), detail_transaksi(*, produk(*))',
          )
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Get transactions by status
  Future<List<Map<String, dynamic>>> getTransactionsByStatus(
    String status,
  ) async {
    try {
      final response = await _supabaseService.client
          .from('transaksi')
          .select(
            '*, users!inner(username, nama_lengkap), detail_transaksi(*, produk(*))',
          )
          .eq('status', status)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Get transactions by date range
  Future<List<Map<String, dynamic>>> getTransactionsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('transaksi')
          .select(
            '*, users!inner(username, nama_lengkap), detail_transaksi(*, produk(*))',
          )
          .gte('created_at', startDate.toIso8601String())
          .lte('created_at', endDate.toIso8601String())
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Cancel transaction
  Future<Map<String, dynamic>> cancelTransaction(int transaksiId) async {
    try {
      // Get transaction details to restore stock
      final transaction = await getTransactionById(transaksiId);
      if (transaction == null) {
        throw Exception('Transaksi tidak ditemukan');
      }

      // Restore stock for mix products
      final details = transaction['details'] as List<dynamic>;
      for (final detail in details) {
        final qty = detail['qty'] as int;
        final mixDetails = detail['mix_details'] as List<dynamic>;

        for (final mix in mixDetails) {
          final namaBahan = mix['nama_bahan'] as String;
          await _stockService.increaseStock(namaBahan, qty);
        }
      }

      // Update transaction status
      final response =
          await _supabaseService.client
              .from('transaksi')
              .update({'status': 'dibatalkan'})
              .eq('id', transaksiId)
              .select()
              .single();

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get total sales by date range
  Future<int> getTotalSalesByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('transaksi')
          .select('total_harga')
          .eq('status', 'aktif')
          .gte('created_at', startDate.toIso8601String())
          .lte('created_at', endDate.toIso8601String());

      int total = 0;
      for (final item in response) {
        total += (item['total_harga'] as num?)?.toInt() ?? 0;
      }
      return total;
    } catch (e) {
      rethrow;
    }
  }

  /// Get transaction count by date range
  Future<int> getTransactionCountByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('transaksi')
          .select('id')
          .eq('status', 'aktif')
          .gte('created_at', startDate.toIso8601String())
          .lte('created_at', endDate.toIso8601String());

      return response.length;
    } catch (e) {
      rethrow;
    }
  }
}
