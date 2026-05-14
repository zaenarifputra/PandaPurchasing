import '../../models/stock_model.dart';

/// Stock Repository Interface
///
/// Interface untuk stock repository.
/// Mendefinisikan contract untuk stock operations.
abstract class StockRepository {
  /// Get all stock items
  Future<List<StockItem>> getStockItems();

  /// Get stock item by ID
  Future<StockItem> getStockItemById(String id);

  /// Update stock quantity
  Future<void> updateStockQuantity(String id, int quantity);

  /// Get critical stock items
  Future<List<StockItem>> getCriticalStockItems();

  /// Get low stock items
  Future<List<StockItem>> getLowStockItems();

  /// Add restock
  Future<RestockHistory> addRestock(RestockHistory restock);

  /// Get restock history
  Future<List<RestockHistory>> getRestockHistory({
    DateTime? startDate,
    DateTime? endDate,
    String? stockItemId,
  });

  /// Add damaged stock report
  Future<DamagedStock> addDamagedStock(DamagedStock damagedStock);

  /// Get damaged stock reports
  Future<List<DamagedStock>> getDamagedStockReports({
    DateTime? startDate,
    DateTime? endDate,
    DamageCategory? category,
  });

  /// Create new stock item
  Future<StockItem> createStockItem(StockItem stockItem);

  /// Update stock item
  Future<StockItem> updateStockItem(StockItem stockItem);

  /// Delete stock item
  Future<void> deleteStockItem(String id);
}
