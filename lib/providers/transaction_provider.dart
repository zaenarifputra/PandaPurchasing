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
