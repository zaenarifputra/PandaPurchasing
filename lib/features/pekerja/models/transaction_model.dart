/// Model untuk satu item di dalam transaksi.
class TransactionItem {
  final String name;
  final int price;
  final int quantity;

  const TransactionItem({
    required this.name,
    required this.price,
    this.quantity = 1,
  });

  int get totalPrice => price * quantity;
}

/// Model untuk satu transaksi lengkap.
class Transaction {
  final String orderId;
  final String status; // 'Aktif', 'Dibatalkan'
  final String paymentMethod; // 'Tunai', 'QRIS'
  final DateTime timestamp;
  final List<TransactionItem> items;

  const Transaction({
    required this.orderId,
    required this.status,
    required this.paymentMethod,
    required this.timestamp,
    required this.items,
  });

  /// Total seluruh item
  int get totalAmount =>
      items.fold(0, (sum, item) => sum + item.totalPrice);
}
