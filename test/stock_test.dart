import 'package:flutter_test/flutter_test.dart';
import 'package:pandapurchasing/models/stock_model.dart';

void main() {
  group('StockItem & StockItemX Tests', () {
    test('JSON serialization & deserialization', () {
      final json = {
        'id': '1',
        'name': 'Ayam Original',
        'currentQuantity': 25,
        'minThreshold': 20,
        'maxThreshold': 50,
        'unit': 'pack',
        'category': 'Bahan Baku',
      };

      final stock = StockItem.fromJson(json);
      expect(stock.id, '1');
      expect(stock.name, 'Ayam Original');
      expect(stock.currentQuantity, 25);
      expect(stock.minThreshold, 20);
      expect(stock.maxThreshold, 50);
      expect(stock.unit, StockUnit.pack);
      expect(stock.category, 'Bahan Baku');

      final serialized = stock.toJson();
      expect(serialized['id'], '1');
      expect(serialized['currentQuantity'], 25);
      expect(serialized['minThreshold'], 20);
    });

    test('Critical Stock status check (Threshold <= 20)', () {
      // 1. Critical cases (quantity <= minThreshold)
      final criticalItem = const StockItem(
        id: '1',
        name: 'Ayam Original',
        currentQuantity: 20, // boundary
        minThreshold: 20,
        maxThreshold: 50,
        unit: StockUnit.pack,
      );
      expect(criticalItem.status, StockStatus.kritis);
      expect(criticalItem.isCritical, isTrue);
      expect(criticalItem.isLow, isFalse);
      expect(criticalItem.isSafe, isFalse);

      final veryCriticalItem = criticalItem.copyWith(currentQuantity: 10);
      expect(veryCriticalItem.status, StockStatus.kritis);
      expect(veryCriticalItem.isCritical, isTrue);

      // 2. Low/menipis cases (quantity <= (min + max) / 2)
      // (20 + 50) / 2 = 35. So <= 35 but > 20 should be low.
      final lowItem = criticalItem.copyWith(currentQuantity: 21);
      expect(lowItem.status, StockStatus.menipis);
      expect(lowItem.isCritical, isFalse);
      expect(lowItem.isLow, isTrue);
      expect(lowItem.isSafe, isFalse);

      final boundaryLowItem = criticalItem.copyWith(currentQuantity: 35);
      expect(boundaryLowItem.status, StockStatus.menipis);
      expect(boundaryLowItem.isLow, isTrue);

      // 3. Safe/aman cases (quantity > 35)
      final safeItem = criticalItem.copyWith(currentQuantity: 36);
      expect(safeItem.status, StockStatus.aman);
      expect(safeItem.isCritical, isFalse);
      expect(safeItem.isLow, isFalse);
      expect(safeItem.isSafe, isTrue);
    });

    test('stockPercentage calculates correctly', () {
      const item = StockItem(
        id: '1',
        name: 'Ayam Original',
        currentQuantity: 25,
        minThreshold: 20,
        maxThreshold: 50,
        unit: StockUnit.pack,
      );
      expect(item.stockPercentage, 50.0);

      final clampItem = item.copyWith(currentQuantity: 60);
      expect(clampItem.stockPercentage, 100.0);

      final zeroItem = item.copyWith(currentQuantity: 0);
      expect(zeroItem.stockPercentage, 0.0);
    });
  });
}
