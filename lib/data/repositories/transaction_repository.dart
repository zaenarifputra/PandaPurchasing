import '../../models/transaction_model.dart';

/// Transaction Repository Interface
///
/// Interface untuk transaction repository.
/// Mendefinisikan contract untuk transaction operations.
abstract class TransactionRepository {
  /// Get all transactions
  Future<List<Transaction>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
    PaymentMethod? paymentMethod,
    TransactionStatus? status,
  });

  /// Get transaction by ID
  Future<Transaction> getTransactionById(String id);

  /// Create new transaction
  Future<Transaction> createTransaction(Transaction transaction);

  /// Cancel transaction
  Future<void> cancelTransaction(String id, String reason);

  /// Get transactions by cashier
  Future<List<Transaction>> getTransactionsByCashier(String cashierId);

  /// Get today's revenue
  Future<int> getTodayRevenue();

  /// Get transaction count
  Future<int> getTransactionCount({DateTime? date, TransactionStatus? status});

  /// Get transactions by date range
  Future<List<Transaction>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  );
}
