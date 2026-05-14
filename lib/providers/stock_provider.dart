import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/stock_model.dart';
import 'repository_providers.dart';

/// All Stock Items Provider
final allStockItemsProvider = FutureProvider<List<StockItem>>((ref) async {
  final repository = ref.watch(stockRepositoryProvider);
  return await repository.getStockItems();
});

/// Critical Stock Items Provider
final criticalStockItemsProvider = FutureProvider<List<StockItem>>((ref) async {
  final repository = ref.watch(stockRepositoryProvider);
  return await repository.getCriticalStockItems();
});

/// Low Stock Items Provider
final lowStockItemsProvider = FutureProvider<List<StockItem>>((ref) async {
  final repository = ref.watch(stockRepositoryProvider);
  return await repository.getLowStockItems();
});

/// Restock History Provider
final restockHistoryProvider = FutureProvider<List<RestockHistory>>((
  ref,
) async {
  final repository = ref.watch(stockRepositoryProvider);
  return await repository.getRestockHistory();
});

/// Damaged Stock Reports Provider
final damagedStockReportsProvider = FutureProvider<List<DamagedStock>>((
  ref,
) async {
  final repository = ref.watch(stockRepositoryProvider);
  return await repository.getDamagedStockReports();
});

/// Stock Item By ID Provider
final stockItemByIdProvider = FutureProvider.family<StockItem, String>((
  ref,
  id,
) async {
  final repository = ref.watch(stockRepositoryProvider);
  return await repository.getStockItemById(id);
});
