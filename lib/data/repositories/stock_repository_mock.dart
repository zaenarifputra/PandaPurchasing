import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'stock_repository.dart';
import '../../models/stock_model.dart';
import '../../mock/data/stock_mock_data.dart';
import '../../core/exceptions/app_exception.dart';

/// Stock Repository Mock Implementation
///
/// Mock implementation dengan in-memory storage untuk functional CRUD.
class StockRepositoryMock implements StockRepository {
  // ⭐ In-memory storage
  static List<StockItem> _stockItems = [...mockStockItems];
  static List<RestockHistory> _restockHistory = [...mockRestockHistory];
  static List<DamagedStock> _damagedStock = [...mockDamagedStock];

  final _uuid = const Uuid();

  // Simulate network delay
  Future<void> _simulateDelay() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<List<StockItem>> getStockItems() async {
    await _simulateDelay();
    return List.from(_stockItems);
  }

  @override
  Future<StockItem> getStockItemById(String id) async {
    await _simulateDelay();

    try {
      return _stockItems.firstWhere((s) => s.id == id);
    } catch (e) {
      throw NotFoundException('Stock item dengan ID $id tidak ditemukan');
    }
  }

  @override
  Future<void> updateStockQuantity(String id, int quantity) async {
    await _simulateDelay();

    final index = _stockItems.indexWhere((s) => s.id == id);
    if (index == -1) {
      throw NotFoundException('Stock item dengan ID $id tidak ditemukan');
    }

    // Validate quantity
    if (quantity < 0) {
      throw ValidationException('Quantity tidak boleh negatif');
    }

    final item = _stockItems[index];

    // Update stock item with new quantity
    _stockItems[index] = item.copyWith(
      currentQuantity: quantity,
      lastRestockDate: DateTime.now(),
    );

    debugPrint('✅ Stock quantity updated: ${item.name} → $quantity');
  }

  @override
  Future<List<StockItem>> getCriticalStockItems() async {
    await _simulateDelay();

    return _stockItems.where((s) => s.isCritical).toList();
  }

  @override
  Future<List<StockItem>> getLowStockItems() async {
    await _simulateDelay();

    return _stockItems.where((s) => s.isLow || s.isCritical).toList();
  }

  @override
  Future<RestockHistory> addRestock(RestockHistory restock) async {
    await _simulateDelay();

    // Verify stock item exists
    final stockItem = await getStockItemById(restock.stockItemId);

    // Validate quantity
    if (restock.quantity <= 0) {
      throw ValidationException('Quantity restock harus lebih dari 0');
    }

    // Update stock quantity
    final newQuantity = stockItem.currentQuantity + restock.quantity;
    await updateStockQuantity(restock.stockItemId, newQuantity);

    // Generate ID if not provided
    final newRestock = restock.copyWith(
      id: restock.id.isEmpty ? _uuid.v4() : restock.id,
      restockDate: DateTime.now(),
    );

    // Add to history (at beginning for newest first)
    _restockHistory.insert(0, newRestock);

    debugPrint('✅ Restock added: ${stockItem.name} +${restock.quantity}');
    return newRestock;
  }

  @override
  Future<RestockHistory> updateRestock(RestockHistory restock) async {
    await _simulateDelay();

    final index = _restockHistory.indexWhere((h) => h.id == restock.id);
    if (index == -1) {
      throw NotFoundException(
        'Restock dengan ID ${restock.id} tidak ditemukan',
      );
    }
    if (restock.quantity <= 0) {
      throw ValidationException('Quantity restock harus lebih dari 0');
    }

    final oldRestock = _restockHistory[index];
    final stockItem = await getStockItemById(oldRestock.stockItemId);
    final newQuantity =
        stockItem.currentQuantity + restock.quantity - oldRestock.quantity;
    if (newQuantity < 0) {
      throw ValidationException('Stock tidak cukup untuk mengedit restock');
    }

    await updateStockQuantity(oldRestock.stockItemId, newQuantity);
    _restockHistory[index] = oldRestock.copyWith(quantity: restock.quantity);

    return _restockHistory[index];
  }

  @override
  Future<void> deleteRestock(String restockId) async {
    await _simulateDelay();

    final index = _restockHistory.indexWhere((h) => h.id == restockId);
    if (index == -1) {
      throw NotFoundException('Restock dengan ID $restockId tidak ditemukan');
    }

    final restock = _restockHistory.removeAt(index);
    debugPrint('✅ Restock deleted: ${restock.stockItemName}');
  }

  @override
  Future<List<RestockHistory>> getRestockHistory({
    DateTime? startDate,
    DateTime? endDate,
    String? stockItemId,
  }) async {
    await _simulateDelay();

    var history = List<RestockHistory>.from(_restockHistory);

    // Filter by date range
    if (startDate != null) {
      history =
          history
              .where(
                (h) =>
                    h.restockDate.isAfter(startDate) ||
                    h.restockDate.isAtSameMomentAs(startDate),
              )
              .toList();
    }
    if (endDate != null) {
      history =
          history
              .where(
                (h) =>
                    h.restockDate.isBefore(endDate) ||
                    h.restockDate.isAtSameMomentAs(endDate),
              )
              .toList();
    }

    // Filter by stock item
    if (stockItemId != null) {
      history = history.where((h) => h.stockItemId == stockItemId).toList();
    }

    return history;
  }

  @override
  Future<DamagedStock> addDamagedStock(DamagedStock damagedStock) async {
    await _simulateDelay();

    // Verify stock item exists
    final stockItem = await getStockItemById(damagedStock.stockItemId);

    // Validate quantity
    if (damagedStock.quantity <= 0) {
      throw ValidationException('Quantity damaged stock harus lebih dari 0');
    }

    // Reduce stock quantity
    final newQuantity = (stockItem.currentQuantity - damagedStock.quantity)
        .clamp(0, 999999);
    await updateStockQuantity(damagedStock.stockItemId, newQuantity);

    // Generate ID if not provided
    final newDamagedStock = damagedStock.copyWith(
      id: damagedStock.id.isEmpty ? _uuid.v4() : damagedStock.id,
      reportDate: DateTime.now(),
    );

    // Add to damaged stock (at beginning for newest first)
    _damagedStock.insert(0, newDamagedStock);

    debugPrint(
      '✅ Damaged stock reported: ${stockItem.name} -${damagedStock.quantity}',
    );
    return newDamagedStock;
  }

  @override
  Future<void> deleteDamagedStock(String damagedStockId) async {
    await _simulateDelay();

    final index = _damagedStock.indexWhere((h) => h.id == damagedStockId);
    if (index == -1) {
      throw NotFoundException(
        'Stok rusak dengan ID $damagedStockId tidak ditemukan',
      );
    }

    final report = _damagedStock.removeAt(index);
    debugPrint('✅ Damaged stock history deleted: ${report.stockItemName}');
  }

  @override
  Future<List<DamagedStock>> getDamagedStockReports({
    DateTime? startDate,
    DateTime? endDate,
    DamageCategory? category,
  }) async {
    await _simulateDelay();

    var reports = List<DamagedStock>.from(_damagedStock);

    // Filter by date range
    if (startDate != null) {
      reports =
          reports
              .where(
                (r) =>
                    r.reportDate.isAfter(startDate) ||
                    r.reportDate.isAtSameMomentAs(startDate),
              )
              .toList();
    }
    if (endDate != null) {
      reports =
          reports
              .where(
                (r) =>
                    r.reportDate.isBefore(endDate) ||
                    r.reportDate.isAtSameMomentAs(endDate),
              )
              .toList();
    }

    // Filter by category
    if (category != null) {
      reports = reports.where((r) => r.category == category).toList();
    }

    return reports;
  }

  @override
  Future<StockItem> createStockItem(StockItem stockItem) async {
    await _simulateDelay();

    // Validate
    if (stockItem.name.isEmpty) {
      throw ValidationException('Nama stock item tidak boleh kosong');
    }
    if (stockItem.minThreshold < 0) {
      throw ValidationException('Min threshold tidak boleh negatif');
    }
    if (stockItem.maxThreshold <= stockItem.minThreshold) {
      throw ValidationException(
        'Max threshold harus lebih besar dari min threshold',
      );
    }

    // Generate ID if not provided
    final newStockItem = stockItem.copyWith(
      id: stockItem.id.isEmpty ? _uuid.v4() : stockItem.id,
    );

    // Add to memory
    _stockItems.add(newStockItem);

    debugPrint('✅ Stock item created: ${newStockItem.name}');
    return newStockItem;
  }

  @override
  Future<StockItem> updateStockItem(StockItem stockItem) async {
    await _simulateDelay();

    final index = _stockItems.indexWhere((s) => s.id == stockItem.id);
    if (index == -1) {
      throw NotFoundException(
        'Stock item dengan ID ${stockItem.id} tidak ditemukan',
      );
    }

    // Validate
    if (stockItem.name.isEmpty) {
      throw ValidationException('Nama stock item tidak boleh kosong');
    }
    if (stockItem.minThreshold < 0) {
      throw ValidationException('Min threshold tidak boleh negatif');
    }
    if (stockItem.maxThreshold <= stockItem.minThreshold) {
      throw ValidationException(
        'Max threshold harus lebih besar dari min threshold',
      );
    }

    // Update in memory
    _stockItems[index] = stockItem;

    debugPrint('✅ Stock item updated: ${stockItem.name}');
    return _stockItems[index];
  }

  @override
  Future<void> deleteStockItem(String id) async {
    await _simulateDelay();

    final index = _stockItems.indexWhere((s) => s.id == id);
    if (index == -1) {
      throw NotFoundException('Stock item dengan ID $id tidak ditemukan');
    }

    final item = _stockItems[index];
    _stockItems.removeAt(index);

    debugPrint('✅ Stock item deleted: ${item.name}');
  }

  // ⭐ Helper: Reset to initial data
  static void reset() {
    _stockItems = [...mockStockItems];
    _restockHistory = [...mockRestockHistory];
    _damagedStock = [...mockDamagedStock];
    debugPrint('🔄 Stock reset to initial data');
  }
}
