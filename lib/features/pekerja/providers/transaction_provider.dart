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
      if (filter == 'Semua') {
        return AsyncValue.data(transactions);
      }

      // Filter by payment method
      List<Transaction> filtered;
      if (filter == 'Tunai') {
        filtered =
            transactions
                .where((t) => t.paymentMethod == PaymentMethod.tunai)
                .toList();
      } else if (filter == 'QRIS') {
        filtered =
            transactions
                .where((t) => t.paymentMethod == PaymentMethod.qris)
                .toList();
      } else {
        filtered = transactions;
      }

      return AsyncValue.data(filtered);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});
