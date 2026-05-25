import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/product_repository.dart';
import '../data/repositories/product_repository_impl.dart';
import '../data/repositories/transaction_repository.dart';
import '../data/repositories/transaction_repository_impl.dart';
import '../data/repositories/stock_repository.dart';
import '../data/repositories/stock_repository_impl.dart';
import 'service_providers.dart';

// ==================== PRODUCTION MODE (With Backend) ====================

/// Product Repository Provider
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryImpl(
    productService: ref.watch(productServiceProvider),
    stockService: ref.watch(stockServiceProvider),
  );
});

/// Transaction Repository Provider
final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepositoryImpl(
    transactionService: ref.watch(transactionServiceProvider),
  );
});

/// Stock Repository Provider
final stockRepositoryProvider = Provider<StockRepository>((ref) {
  return StockRepositoryImpl(
    stockService: ref.watch(stockServiceProvider),
    restockService: ref.watch(restockServiceProvider),
    damagedStockService: ref.watch(damagedStockServiceProvider),
  );
});
