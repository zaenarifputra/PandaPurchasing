import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'transaction_repository.dart';
import '../../models/transaction_model.dart';
import '../../mock/data/transaction_mock_data.dart';
import '../../core/exceptions/app_exception.dart';

/// Transaction Repository Mock Implementation
///
/// Mock implementation dengan in-memory storage untuk functional CRUD.
class TransactionRepositoryMock implements TransactionRepository {
  // ⭐ In-memory storage
  static List<Transaction> _transactions = [...mockTransactions];

  final _uuid = const Uuid();
  static int _transactionCounter = 42; // Start from #0042

  // Simulate network delay
  Future<void> _simulateDelay() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<List<Transaction>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
    PaymentMethod? paymentMethod,
    TransactionStatus? status,
  }) async {
    await _simulateDelay();

    var transactions = List<Transaction>.from(_transactions);

    // Filter by date range
    if (startDate != null) {
      transactions =
          transactions
              .where(
                (t) =>
                    t.transactionDate.isAfter(startDate) ||
                    t.transactionDate.isAtSameMomentAs(startDate),
              )
              .toList();
    }
    if (endDate != null) {
      transactions =
          transactions
              .where(
                (t) =>
                    t.transactionDate.isBefore(endDate) ||
                    t.transactionDate.isAtSameMomentAs(endDate),
              )
              .toList();
    }

    // Filter by payment method
    if (paymentMethod != null) {
      transactions =
          transactions.where((t) => t.paymentMethod == paymentMethod).toList();
    }

    // Filter by status
    if (status != null) {
      transactions = transactions.where((t) => t.status == status).toList();
    }

    return transactions;
  }

  @override
  Future<Transaction> getTransactionById(String id) async {
    await _simulateDelay();

    try {
      return _transactions.firstWhere((t) => t.id == id);
    } catch (e) {
      throw NotFoundException('Transaction dengan ID $id tidak ditemukan');
    }
  }

  @override
  Future<Transaction> createTransaction(Transaction transaction) async {
    await _simulateDelay();

    // Generate ID and transaction number
    _transactionCounter++;
    final transactionNumber =
        '#${_transactionCounter.toString().padLeft(4, '0')}';

    final newTransaction = transaction.copyWith(
      id: _uuid.v4(),
      transactionNumber: transactionNumber,
      transactionDate: DateTime.now(),
    );

    // Add to memory (at beginning for newest first)
    _transactions.insert(0, newTransaction);

    debugPrint('✅ Transaction created: $transactionNumber');
    return newTransaction;
  }

  @override
  Future<void> cancelTransaction(String id, String reason) async {
    await _simulateDelay();

    final index = _transactions.indexWhere((t) => t.id == id);
    if (index == -1) {
      throw NotFoundException('Transaction dengan ID $id tidak ditemukan');
    }

    // Update status
    _transactions[index] = _transactions[index].copyWith(
      status: TransactionStatus.dibatalkan,
      notes: reason,
    );

    debugPrint(
      '✅ Transaction cancelled: ${_transactions[index].transactionNumber}',
    );
  }

  @override
  Future<List<Transaction>> getTransactionsByCashier(String cashierId) async {
    await _simulateDelay();

    return _transactions.where((t) => t.cashierId == cashierId).toList();
  }

  @override
  Future<int> getTodayRevenue() async {
    await _simulateDelay();

    final today = DateTime.now();
    final todayTransactions =
        _transactions.where((t) {
          return t.transactionDate.year == today.year &&
              t.transactionDate.month == today.month &&
              t.transactionDate.day == today.day &&
              t.status == TransactionStatus.aktif;
        }).toList();

    return todayTransactions.fold<int>(0, (sum, t) => sum + t.totalAmount);
  }

  @override
  Future<int> getTransactionCount({
    DateTime? date,
    TransactionStatus? status,
  }) async {
    await _simulateDelay();

    var transactions = List<Transaction>.from(_transactions);

    // Filter by date
    if (date != null) {
      transactions =
          transactions.where((t) {
            return t.transactionDate.year == date.year &&
                t.transactionDate.month == date.month &&
                t.transactionDate.day == date.day;
          }).toList();
    }

    // Filter by status
    if (status != null) {
      transactions = transactions.where((t) => t.status == status).toList();
    }

    return transactions.length;
  }

  @override
  Future<List<Transaction>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    return await getTransactions(startDate: startDate, endDate: endDate);
  }

  // ⭐ Helper: Reset to initial data
  static void reset() {
    _transactions = [...mockTransactions];
    _transactionCounter = 42;
    debugPrint('🔄 Transactions reset to initial data');
  }
}
