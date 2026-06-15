import 'package:flutter/foundation.dart';
import 'transaction_repository.dart';
import '../../models/transaction_model.dart';
import '../services/transaction_service.dart';

/// Transaction Repository Implementation
///
/// Implementasi dari TransactionRepository interface dengan Supabase.
class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionService _transactionService;

  TransactionRepositoryImpl({required TransactionService transactionService})
    : _transactionService = transactionService;

  @override
  Future<List<Transaction>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
    PaymentMethod? paymentMethod,
    TransactionStatus? status,
  }) async {
    try {
      if (startDate != null && endDate != null) {
        final response = await _transactionService.getTransactionsByDateRange(
          startDate: startDate,
          endDate: endDate,
        );
        final transactions =
            response.map((json) => _mapToTransaction(json)).toList();
        return _applyTransactionFilters(
          transactions,
          paymentMethod: paymentMethod,
          status: status,
        );
      }
      final response = await _transactionService.getAllTransactions();
      final transactions =
          response.map((json) => _mapToTransaction(json)).toList();
      return _applyTransactionFilters(
        transactions,
        paymentMethod: paymentMethod,
        status: status,
      );
    } catch (e) {
      throw Exception('Gagal mengambil transaksi: ${e.toString()}');
    }
  }

  @override
  Future<Transaction> getTransactionById(String transactionId) async {
    try {
      final id = int.parse(transactionId);
      final response = await _transactionService.getTransactionById(id);
      if (response == null) {
        throw Exception('Transaksi tidak ditemukan');
      }
      return _mapToTransactionWithDetails(response);
    } catch (e) {
      throw Exception('Gagal mengambil transaksi: ${e.toString()}');
    }
  }

  @override
  Future<List<Transaction>> getTransactionsByCashier(String cashierId) async {
    try {
      final response = await _transactionService.getTransactionsByUser(
        cashierId,
      );
      return response.map((json) => _mapToTransaction(json)).toList();
    } catch (e) {
      throw Exception('Gagal mengambil transaksi: ${e.toString()}');
    }
  }

  @override
  Future<List<Transaction>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final response = await _transactionService.getTransactionsByDateRange(
        startDate: startDate,
        endDate: endDate,
      );
      return response.map((json) => _mapToTransaction(json)).toList();
    } catch (e) {
      throw Exception('Gagal mengambil transaksi: ${e.toString()}');
    }
  }

  @override
  Future<Transaction> createTransaction(Transaction transaction) async {
    try {
      // Map items ke format yang dibutuhkan RPC buat_transaksi
      final rpcItems =
          transaction.items.map((item) {
            final map = <String, dynamic>{
              'produk_id': int.parse(item.productId),
              'qty': item.quantity,
            };
            // Untuk mix products, tambahkan mix_items
            if (item.selectedBahan.isNotEmpty) {
              map['mix_items'] =
                  item.selectedBahan.map((b) => _parseBahanName(b)).toList();
            }
            if (item.catatan != null) {
              map['catatan'] = item.catatan;
            }
            final extraStock = _extraStockFromCatatan(
              item.catatan,
              item.quantity,
            );
            if (extraStock.isNotEmpty) {
              map['extra_stock'] = extraStock;
            }
            return map;
          }).toList();

      // Tentukan metode pembayaran
      final metodePembayaran =
          transaction.paymentMethod == PaymentMethod.qris ? 'qris' : 'tunai';

      if (kDebugMode) {
        debugPrint(
          '[TRX] Calling RPC buat_transaksi with ${rpcItems.length} items...',
        );
      }

      // Panggil RPC — atomic (stok + transaksi dalam 1 operasi)
      final rpcResult = await _transactionService.createTransactionViaRpc(
        userId: transaction.cashierId,
        items: rpcItems,
        metodePembayaran: metodePembayaran,
      );

      if (kDebugMode) {
        debugPrint('[TRX] RPC success: $rpcResult');
      }

      // Construct transaction from RPC result + original data
      // (skip secondary getTransactionById call to avoid potential failures)
      final transaksiId = rpcResult['transaksi_id'];
      final totalHarga = rpcResult['total_harga'] as int? ?? 0;

      return Transaction(
        id: transaksiId.toString(),
        transactionNumber: 'TRX-$transaksiId',
        transactionDate: DateTime.now(),
        cashierId: transaction.cashierId,
        cashierName: transaction.cashierName,
        paymentMethod: transaction.paymentMethod,
        status: TransactionStatus.aktif,
        items:
            transaction.items.isEmpty
                ? [
                  TransactionItem(
                    productId: '0',
                    productName: 'Pesanan',
                    quantity: 1,
                    pricePerItem: totalHarga,
                  ),
                ]
                : transaction.items,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[TRX] Error: $e');
      }
      final msg = e.toString();
      final lowerMsg = msg.toLowerCase();
      if (lowerMsg.contains('stok') && lowerMsg.contains('tidak mencukupi')) {
        rethrow; // Preserve stok error message
      }
      throw Exception('Gagal membuat transaksi: $msg');
    }
  }

  @override
  Future<void> cancelTransaction(String transactionId, String reason) async {
    try {
      final id = int.parse(transactionId);
      await _transactionService.cancelTransaction(id);
    } catch (e) {
      throw Exception('Gagal membatalkan transaksi: ${e.toString()}');
    }
  }

  @override
  Future<int> getTodayRevenue() async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = DateTime(
        now.year,
        now.month,
        now.day + 1,
      ).subtract(const Duration(microseconds: 1));

      final totalSales = await _transactionService.getTotalSalesByDateRange(
        startDate: startOfDay,
        endDate: endOfDay,
      );
      return totalSales;
    } catch (e) {
      throw Exception('Gagal mengambil pendapatan hari ini: ${e.toString()}');
    }
  }

  @override
  Future<int> getTransactionCount({
    DateTime? date,
    TransactionStatus? status,
  }) async {
    try {
      if (date != null) {
        final startOfDay = DateTime(date.year, date.month, date.day);
        final endOfDay = DateTime(
          date.year,
          date.month,
          date.day + 1,
        ).subtract(const Duration(microseconds: 1));

        final count = await _transactionService.getTransactionCountByDateRange(
          startDate: startOfDay,
          endDate: endOfDay,
        );
        return count;
      }

      final transactions = await _transactionService.getAllTransactions();
      return transactions.length;
    } catch (e) {
      throw Exception('Gagal mengambil jumlah transaksi: ${e.toString()}');
    }
  }

  // Helper methods
  List<Transaction> _applyTransactionFilters(
    List<Transaction> transactions, {
    PaymentMethod? paymentMethod,
    TransactionStatus? status,
  }) {
    return transactions.where((transaction) {
      final matchesPayment =
          paymentMethod == null || transaction.paymentMethod == paymentMethod;
      final matchesStatus = status == null || transaction.status == status;
      return matchesPayment && matchesStatus;
    }).toList();
  }

  Transaction _mapToTransaction(Map<String, dynamic> json) {
    final users = json['users'] as Map<String, dynamic>;
    final totalHarga = json['total_harga'] as int? ?? 0;

    // Parse detail_transaksi if available (joined query)
    List<TransactionItem> items = [];
    if (json['detail_transaksi'] != null) {
      final details = json['detail_transaksi'] as List<dynamic>;
      items =
          details.map((detail) {
            final produk = detail['produk'] as Map<String, dynamic>?;
            final tipe = produk?['tipe'] as String? ?? '';
            final varian = produk?['varian'] as String? ?? '';
            return TransactionItem(
              productId: detail['produk_id'].toString(),
              productName: _formatProductName(tipe, varian),
              quantity: detail['qty'] as int? ?? 1,
              pricePerItem: detail['harga_satuan'] as int? ?? 0,
              catatan: detail['catatan'] as String?,
            );
          }).toList();
    }

    // If no details joined but we have total_harga, create a placeholder item
    // so totalAmount calculation works
    if (items.isEmpty && totalHarga > 0) {
      items = [
        TransactionItem(
          productId: '0',
          productName: 'Pesanan',
          quantity: 1,
          pricePerItem: totalHarga,
        ),
      ];
    }

    return Transaction(
      id: json['id'].toString(),
      transactionNumber: 'TRX-${json['id']}',
      transactionDate: DateTime.parse(json['created_at'] as String),
      cashierId: json['user_id'] as String,
      cashierName: users['nama_lengkap'] as String,
      paymentMethod: _parsePaymentMethod(json['metode_pembayaran']),
      status:
          json['status'] == 'aktif'
              ? TransactionStatus.aktif
              : TransactionStatus.dibatalkan,
      items: items,
      notes: null,
    );
  }

  Transaction _mapToTransactionWithDetails(Map<String, dynamic> json) {
    final users = json['users'] as Map<String, dynamic>;
    final details = json['details'] as List<dynamic>;

    final items =
        details.map((detail) {
          final produk = detail['produk'] as Map<String, dynamic>;
          final mixDetails = detail['mix_details'] as List<dynamic>;

          final selectedBahan =
              mixDetails
                  .map((mix) => _formatBahanName(mix['nama_bahan'] as String))
                  .toList();

          return TransactionItem(
            productId: detail['produk_id'].toString(),
            productName: _formatProductName(
              produk['tipe'] as String,
              produk['varian'] as String,
            ),
            quantity: detail['qty'] as int,
            pricePerItem: detail['harga_satuan'] as int,
            selectedBahan: selectedBahan,
            catatan: detail['catatan'] as String?,
          );
        }).toList();

    return Transaction(
      id: json['id'].toString(),
      transactionNumber: 'TRX-${json['id']}',
      transactionDate: DateTime.parse(json['created_at'] as String),
      cashierId: json['user_id'] as String,
      cashierName: users['nama_lengkap'] as String,
      paymentMethod: _parsePaymentMethod(json['metode_pembayaran']),
      status:
          json['status'] == 'aktif'
              ? TransactionStatus.aktif
              : TransactionStatus.dibatalkan,
      items: items,
      notes: null,
    );
  }

  String _formatProductName(String tipe, String varian) {
    if (varian == 'mix') return 'Mix';

    final tipeName = _formatTipeName(tipe);
    final varianName = _formatVarianName(varian);
    return '$tipeName - $varianName';
  }

  String _formatTipeName(String tipe) {
    switch (tipe) {
      case 'kukus_kecil':
        return 'Dimsum Kukus Kecil';
      case 'kukus_besar':
        return 'Dimsum Kukus Besar';
      case 'mentai':
        return 'Dimsum Mentai';
      case 'mix':
        return 'Dimsum Mix';
      default:
        return tipe
            .replaceAll('_', ' ')
            .split(RegExp(r'\s+'))
            .where((word) => word.isNotEmpty)
            .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
            .join(' ');
    }
  }

  String _formatVarianName(String varian) {
    switch (varian) {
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
      case 'mix':
        return 'Mix';
      default:
        return varian;
    }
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

  String _parseBahanName(String label) {
    switch (label) {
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
        return label;
    }
  }

  List<Map<String, dynamic>> _extraStockFromCatatan(
    String? catatan,
    int quantity,
  ) {
    if (catatan == null || catatan.trim().isEmpty) return const [];

    final extraStock = <Map<String, dynamic>>[];
    final sauceName = _catatanValue(catatan, 'Saus');
    if (sauceName != null) {
      extraStock.add({
        'nama_bahan': _parseExtraStockName(sauceName),
        'qty': quantity,
      });
    }

    final plasticName = _catatanValue(catatan, 'Plastik');
    if (plasticName != null) {
      extraStock.add({
        'nama_bahan': _parseExtraStockName(plasticName),
        'qty': 1,
      });
    }

    return extraStock;
  }

  String? _catatanValue(String catatan, String label) {
    final match = RegExp('$label:\\s*([^|]+)').firstMatch(catatan);
    final value = match?.group(1)?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  String _parseExtraStockName(String label) {
    final normalized = label.toLowerCase().replaceAll('_', ' ').trim();
    if (normalized.contains('saus sambal')) return 'saus_sambal';
    if (normalized.contains('saus mentai')) return 'saus_mentai';
    if (normalized.contains('chili oil') || normalized.contains('chilli oil')) {
      return 'chili_oil';
    }
    if (normalized.contains('mayones') || normalized.contains('mayo')) {
      return 'mayones';
    }
    if (normalized.contains('saus tomat')) return 'saus_tomat';
    if (normalized.contains('plastik besar')) return 'plastik_besar';
    if (normalized.contains('plastik kecil')) return 'plastik_kecil';
    return normalized
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }

  /// Parse metode pembayaran dari database
  PaymentMethod _parsePaymentMethod(dynamic value) {
    if (value == null) return PaymentMethod.tunai;
    final str = value.toString().toLowerCase();
    if (str == 'qris') return PaymentMethod.qris;
    return PaymentMethod.tunai;
  }
}
