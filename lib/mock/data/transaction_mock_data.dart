import '../../models/transaction_model.dart';

/// Mock Transactions
final List<Transaction> mockTransactions = [
  Transaction(
    id: 'trx-1',
    transactionNumber: '#0042',
    transactionDate: DateTime(2026, 4, 22, 14, 20),
    cashierId: '2',
    cashierName: 'Budi Santoso',
    paymentMethod: PaymentMethod.tunai,
    status: TransactionStatus.aktif,
    items: const [
      TransactionItem(
        productId: 'kk-1',
        productName: 'Siomay Ayam',
        quantity: 2,
        pricePerItem: 15000,
      ),
      TransactionItem(
        productId: 'kb-3',
        productName: 'Mix',
        quantity: 1,
        pricePerItem: 45000,
        selectedBahan: ['Ayam Original', 'Ayam Udang'],
      ),
    ],
  ),
  Transaction(
    id: 'trx-2',
    transactionNumber: '#0041',
    transactionDate: DateTime(2026, 4, 22, 11, 5),
    cashierId: '2',
    cashierName: 'Budi Santoso',
    paymentMethod: PaymentMethod.qris,
    status: TransactionStatus.aktif,
    items: const [
      TransactionItem(
        productId: 'mt-1',
        productName: 'Ayam Mentai',
        quantity: 3,
        pricePerItem: 22000,
      ),
    ],
  ),
  Transaction(
    id: 'trx-3',
    transactionNumber: '#0040',
    transactionDate: DateTime(2026, 4, 22, 9, 45),
    cashierId: '2',
    cashierName: 'Budi Santoso',
    paymentMethod: PaymentMethod.qris,
    status: TransactionStatus.dibatalkan,
    items: const [
      TransactionItem(
        productId: 'kb-1',
        productName: 'Bakpao Ayam Jumbo',
        quantity: 5,
        pricePerItem: 12000,
      ),
    ],
    notes: 'Dibatalkan oleh customer',
  ),
  Transaction(
    id: 'trx-4',
    transactionNumber: '#0039',
    transactionDate: DateTime(2026, 4, 22, 8, 15),
    cashierId: '2',
    cashierName: 'Budi Santoso',
    paymentMethod: PaymentMethod.tunai,
    status: TransactionStatus.aktif,
    items: const [
      TransactionItem(
        productId: 'kk-3',
        productName: 'Hakau Udang Kristal',
        quantity: 2,
        pricePerItem: 22000,
      ),
      TransactionItem(
        productId: 'kk-5',
        productName: 'Ceker Ayam Dimsum',
        quantity: 1,
        pricePerItem: 14000,
      ),
    ],
  ),
  Transaction(
    id: 'trx-5',
    transactionNumber: '#0038',
    transactionDate: DateTime(2026, 4, 21, 16, 30),
    cashierId: '2',
    cashierName: 'Budi Santoso',
    paymentMethod: PaymentMethod.qris,
    status: TransactionStatus.aktif,
    items: const [
      TransactionItem(
        productId: 'kb-4',
        productName: 'Premium Mix',
        quantity: 1,
        pricePerItem: 65000,
        selectedBahan: ['Sapi Lada Hitam', 'Kepiting Merah'],
      ),
    ],
  ),
];
