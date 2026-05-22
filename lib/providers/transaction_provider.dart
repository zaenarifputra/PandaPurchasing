import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/transaction_model.dart';
import 'repository_providers.dart';

/// All Transactions Provider
final allTransactionsProvider = FutureProvider<List<Transaction>>((ref) async {
  final repository = ref.watch(transactionRepositoryProvider);
  return await repository.getTransactions();
});

/// Transaction Filter Provider
final transactionFilterProvider = StateProvider<PaymentMethod?>((ref) => null);

/// Filtered Transactions Provider
final filteredTransactionsProvider = FutureProvider<List<Transaction>>((
  ref,
) async {
  final filter = ref.watch(transactionFilterProvider);
  final repository = ref.watch(transactionRepositoryProvider);

  if (filter == null) {
    return await repository.getTransactions();
  }

  return await repository.getTransactions(paymentMethod: filter);
});

/// Today Revenue Provider
final todayRevenueProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(transactionRepositoryProvider);
  return await repository.getTodayRevenue();
});

/// Today Transaction Count Provider
final todayTransactionCountProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(transactionRepositoryProvider);
  return await repository.getTransactionCount(
    date: DateTime.now(),
    status: TransactionStatus.aktif,
  );
});

/// Top Selling Product Today Provider
final topSellingProductTodayProvider = FutureProvider<String?>((ref) async {
  final repository = ref.watch(transactionRepositoryProvider);
  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);
  final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

  final transactions = await repository.getTransactionsByDateRange(
    startOfDay,
    endOfDay,
  );

  if (transactions.isEmpty) return null;

  final Map<String, int> productSales = {};
  for (final tx in transactions) {
    if (tx.status == TransactionStatus.aktif) {
      for (final item in tx.items) {
        // Skip default placeholder item
        if (item.productId == '0') continue;
        
        productSales[item.productName] = 
            (productSales[item.productName] ?? 0) + item.quantity;
      }
    }
  }

  if (productSales.isEmpty) return null;

  String? topProduct;
  int maxQty = 0;
  productSales.forEach((name, qty) {
    if (qty > maxQty) {
      maxQty = qty;
      topProduct = name;
    }
  });

  return topProduct;
});

/// Yesterday Revenue Provider
final yesterdayRevenueProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(transactionRepositoryProvider);
  final now = DateTime.now();
  final yesterday = now.subtract(const Duration(days: 1));
  final startOfYesterday = DateTime(yesterday.year, yesterday.month, yesterday.day);
  final endOfYesterday = DateTime(yesterday.year, yesterday.month, yesterday.day, 23, 59, 59);

  final transactions = await repository.getTransactionsByDateRange(
    startOfYesterday,
    endOfYesterday,
  );

  int total = 0;
  for (final tx in transactions) {
    if (tx.status == TransactionStatus.aktif) {
      total += tx.totalAmount;
    }
  }
  return total;
});
