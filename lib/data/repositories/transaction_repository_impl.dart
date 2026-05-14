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
        return response.map((json) => _mapToTransaction(json)).toList();
      }
      final response = await _transactionService.getAllTransactions();
      return response.map((json) => _mapToTransaction(json)).toList();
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
      // Calculate total
      final totalHarga = transaction.items.fold(
        0,
        (sum, item) => sum + item.totalPrice,
      );

      // Map items to database format
      final dbItems =
          transaction.items.map((item) {
            return {
              'produk_id': int.parse(item.productId),
              'qty': item.quantity,
              'harga_satuan': item.pricePerItem,
              'subtotal': item.totalPrice,
              'selected_bahan': item.selectedBahan,
            };
          }).toList();

      final response = await _transactionService.createTransaction(
        userId: transaction.cashierId,
        totalHarga: totalHarga,
        items: dbItems,
      );

      // Get full transaction with details
      final fullTransaction = await getTransactionById(
        response['id'].toString(),
      );
      return fullTransaction;
    } catch (e) {
      throw Exception('Gagal membuat transaksi: ${e.toString()}');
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
      final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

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
        final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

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
  Transaction _mapToTransaction(Map<String, dynamic> json) {
    final users = json['users'] as Map<String, dynamic>;

    return Transaction(
      id: json['id'].toString(),
      transactionNumber: 'TRX-${json['id']}',
      transactionDate: DateTime.parse(json['created_at'] as String),
      cashierId: json['user_id'] as String,
      cashierName: users['nama_lengkap'] as String,
      paymentMethod: PaymentMethod.tunai, // Default, bisa disesuaikan
      status:
          json['status'] == 'aktif'
              ? TransactionStatus.aktif
              : TransactionStatus.dibatalkan,
      items: [], // Will be filled in getTransactionById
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
          );
        }).toList();

    return Transaction(
      id: json['id'].toString(),
      transactionNumber: 'TRX-${json['id']}',
      transactionDate: DateTime.parse(json['created_at'] as String),
      cashierId: json['user_id'] as String,
      cashierName: users['nama_lengkap'] as String,
      paymentMethod: PaymentMethod.tunai,
      status:
          json['status'] == 'aktif'
              ? TransactionStatus.aktif
              : TransactionStatus.dibatalkan,
      items: items,
      notes: null,
    );
  }

  String _formatProductName(String tipe, String varian) {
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
      default:
        return tipe;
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
}
