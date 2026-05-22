import 'package:flutter_test/flutter_test.dart';
import 'package:pandapurchasing/models/transaction_model.dart';

void main() {
  group('Transaction & TransactionItem Tests', () {
    test('JSON serialization & deserialization', () {
      final json = {
        'id': 'tx-123',
        'transactionNumber': 'TRX-20260522-001',
        'transactionDate': '2026-05-22T10:00:00.000Z',
        'cashierId': 'user-123',
        'cashierName': 'Budi',
        'paymentMethod': 'tunai',
        'status': 'aktif',
        'items': [
          {
            'productId': 'prod-1',
            'productName': 'Dimsum Ayam Ori',
            'quantity': 3,
            'pricePerItem': 15000,
            'selectedBahan': [],
          }
        ],
        'notes': 'No special request',
      };

      final transaction = Transaction.fromJson(json);
      expect(transaction.id, 'tx-123');
      expect(transaction.transactionNumber, 'TRX-20260522-001');
      expect(transaction.transactionDate, DateTime.utc(2026, 5, 22, 10));
      expect(transaction.cashierId, 'user-123');
      expect(transaction.cashierName, 'Budi');
      expect(transaction.paymentMethod, PaymentMethod.tunai);
      expect(transaction.status, TransactionStatus.aktif);
      expect(transaction.items.length, 1);
      expect(transaction.items[0].productId, 'prod-1');
      expect(transaction.items[0].quantity, 3);
      expect(transaction.items[0].pricePerItem, 15000);
      expect(transaction.notes, 'No special request');

      final serialized = transaction.toJson();
      expect(serialized['id'], 'tx-123');
      expect(serialized['paymentMethod'], 'tunai');
      expect(serialized['status'], 'aktif');
    });

    test('Helper extensions compute correctly', () {
      final item1 = const TransactionItem(
        productId: 'prod-1',
        productName: 'Dimsum Ayam Ori',
        quantity: 2,
        pricePerItem: 15000,
      );
      final item2 = const TransactionItem(
        productId: 'prod-2',
        productName: 'Dimsum Ayam Udang',
        quantity: 3,
        pricePerItem: 18000,
      );

      expect(item1.totalPrice, 30000);
      expect(item2.totalPrice, 54000);

      final transaction = Transaction(
        id: 'tx-123',
        transactionNumber: 'TRX-1',
        transactionDate: DateTime.now(),
        cashierId: 'cashier-1',
        cashierName: 'Asep',
        paymentMethod: PaymentMethod.qris,
        status: TransactionStatus.aktif,
        items: [item1, item2],
      );

      expect(transaction.totalAmount, 84000);
      expect(transaction.totalItems, 5);
      expect(transaction.isActive, isTrue);
      expect(transaction.isCancelled, isFalse);

      final cancelledTx = transaction.copyWith(status: TransactionStatus.dibatalkan);
      expect(cancelledTx.isActive, isFalse);
      expect(cancelledTx.isCancelled, isTrue);
    });
  });
}
