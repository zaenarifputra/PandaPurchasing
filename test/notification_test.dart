import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pandapurchasing/features/pekerja/models/notification_model.dart';

// Copying helper mappers to verify business mapping contract
NotificationType mapType(String? type) {
  switch (type) {
    case 'stok_kritis':
    case 'restock':
      return NotificationType.restock;
    case 'transaksi':
      return NotificationType.order;
    case 'produk':
      return NotificationType.schedule;
    default:
      return NotificationType.shift;
  }
}

String? actionLabelForType(NotificationType type) {
  switch (type) {
    case NotificationType.restock:
      return 'Lihat Stok';
    case NotificationType.order:
      return 'Lihat Detail';
    case NotificationType.shift:
    case NotificationType.schedule:
      return null;
  }
}

int tabIndexForType(NotificationType type) {
  switch (type) {
    case NotificationType.restock:
      return 3;
    case NotificationType.order:
      return 2;
    case NotificationType.shift:
    case NotificationType.schedule:
      return 0;
  }
}

void main() {
  group('PekerjaNotification Model & Helper Tests', () {
    test('Notification model computes correct styling based on type', () {
      const restockNotif = PekerjaNotification(
        id: '1',
        title: 'Restock',
        description: 'Bahan A +10',
        timeAgo: '1m ago',
        type: NotificationType.restock,
      );

      expect(restockNotif.icon, Icons.shopping_bag_outlined);
      expect(restockNotif.iconBackgroundColor, const Color(0xFFFEE2E2));
      expect(restockNotif.iconColor, const Color(0xFFEF4444));

      const orderNotif = PekerjaNotification(
        id: '2',
        title: 'Order',
        description: 'New order',
        timeAgo: '5m ago',
        type: NotificationType.order,
      );

      expect(orderNotif.icon, Icons.shopping_cart_outlined);
      expect(orderNotif.iconBackgroundColor, const Color(0xFFD1FAE5));
      expect(orderNotif.iconColor, const Color(0xFF059669));
    });

    test('DB Notification Type Mapping logic', () {
      expect(mapType('stok_kritis'), NotificationType.restock);
      expect(mapType('restock'), NotificationType.restock);
      expect(mapType('transaksi'), NotificationType.order);
      expect(mapType('produk'), NotificationType.schedule);
      expect(mapType('unknown_type'), NotificationType.shift);
      expect(mapType(null), NotificationType.shift);
    });

    test('Action Label mapping rules', () {
      expect(actionLabelForType(NotificationType.restock), 'Lihat Stok');
      expect(actionLabelForType(NotificationType.order), 'Lihat Detail');
      expect(actionLabelForType(NotificationType.shift), isNull);
      expect(actionLabelForType(NotificationType.schedule), isNull);
    });

    test('Notification Action Tab Redirection index mapping', () {
      expect(tabIndexForType(NotificationType.restock), 3); // switch to Produk
      expect(tabIndexForType(NotificationType.order), 2);   // switch to Riwayat
      expect(tabIndexForType(NotificationType.shift), 0);   // stay on Dashboard
      expect(tabIndexForType(NotificationType.schedule), 0); // stay on Dashboard
    });
  });
}
