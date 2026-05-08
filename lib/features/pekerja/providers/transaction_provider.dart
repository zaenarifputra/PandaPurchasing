import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/transaction_model.dart';

/// Dummy data riwayat transaksi sesuai Figma
final _dummyTransactions = <Transaction>[
  Transaction(
    orderId: '#0042',
    status: 'Aktif',
    paymentMethod: 'Tunai',
    timestamp: DateTime(2026, 4, 22, 14, 20),
    items: const [
      TransactionItem(name: 'Bawang Merah (5kg)', price: 125000),
      TransactionItem(name: 'Cabai Rawit (2kg)', price: 140000),
      TransactionItem(name: 'Minyak Goreng (10L)', price: 180000),
    ],
  ),
  Transaction(
    orderId: '#0042',
    status: 'Aktif',
    paymentMethod: 'QRIS',
    timestamp: DateTime(2026, 4, 22, 11, 5),
    items: const [
      TransactionItem(name: 'Daging Sapi Prime (3kg)', price: 540000),
    ],
  ),
  Transaction(
    orderId: '#0042',
    status: 'Dibatalkan',
    paymentMethod: 'QRIS',
    timestamp: DateTime(2026, 4, 22, 9, 45),
    items: const [
      TransactionItem(name: 'Ayam Potong (10 ekor)', price: 450000),
    ],
  ),
  Transaction(
    orderId: '#0042',
    status: 'Aktif',
    paymentMethod: 'QRIS',
    timestamp: DateTime(2026, 4, 22, 8, 15),
    items: const [
      TransactionItem(name: 'Susu UHT (12 Box)', price: 216000),
      TransactionItem(name: 'Telur Ayam (2 Peti)', price: 580000),
    ],
  ),
];

/// Provider: semua transaksi
final allTransactionsProvider = Provider<List<Transaction>>((ref) {
  return _dummyTransactions;
});

/// Provider: filter method aktif
final transactionFilterProvider = StateProvider<String>((ref) => 'Semua');

/// Provider: transaksi yang sudah difilter
final filteredTransactionsProvider = Provider<List<Transaction>>((ref) {
  final filter = ref.watch(transactionFilterProvider);
  final all = ref.watch(allTransactionsProvider);

  if (filter == 'Semua') return all;
  return all.where((t) => t.paymentMethod == filter).toList();
});
