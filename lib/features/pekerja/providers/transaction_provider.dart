import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/transaction_model.dart';
import '../../../providers/transaction_provider.dart' as global;

// Re-export providers from global transaction_provider
// This maintains backward compatibility with existing code

/// Provider: semua transaksi
final allTransactionsProvider = global.allTransactionsProvider;

/// Provider: filter method aktif
final transactionFilterProvider = StateProvider<String>((ref) => 'Semua');

/// Provider: transaksi yang sudah difilter
final filteredTransactionsProvider = Provider<AsyncValue<List<Transaction>>>((
  ref,
) {
  final filter = ref.watch(transactionFilterProvider);
  final allTransactions = ref.watch(global.allTransactionsProvider);

  return allTransactions.when(
    data: (transactions) {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final startOfTomorrow = DateTime(now.year, now.month, now.day + 1);
      final todayTransactions =
          transactions
              .where(
                (transaction) =>
                    transaction.status == TransactionStatus.aktif &&
                    !transaction.transactionDate.isBefore(startOfDay) &&
                    transaction.transactionDate.isBefore(startOfTomorrow),
              )
              .toList();

      if (filter == 'Semua') {
        return AsyncValue.data(todayTransactions);
      }

      // Filter by payment method
      List<Transaction> filtered;
      if (filter == 'Tunai') {
        filtered =
            todayTransactions
                .where((t) => t.paymentMethod == PaymentMethod.tunai)
                .toList();
      } else if (filter == 'QRIS') {
        filtered =
            todayTransactions
                .where((t) => t.paymentMethod == PaymentMethod.qris)
                .toList();
      } else {
        filtered = todayTransactions;
      }

      return AsyncValue.data(filtered);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});
