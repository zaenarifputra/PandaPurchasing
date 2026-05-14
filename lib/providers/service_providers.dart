import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/services/supabase_service.dart';
import '../data/services/storage_service.dart';
import '../data/services/session_service.dart';
import '../data/services/product_service.dart';
import '../data/services/stock_service.dart';
import '../data/services/restock_service.dart';
import '../data/services/damaged_stock_service.dart';
import '../data/services/transaction_service.dart';

/// Service Providers
///
/// Centralized providers untuk semua services.

// ==================== CORE SERVICES ====================

final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService();
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

final sessionServiceProvider = Provider<SessionService>((ref) {
  return SessionService(storageService: ref.watch(storageServiceProvider));
});

// ==================== BUSINESS SERVICES ====================

final productServiceProvider = Provider<ProductService>((ref) {
  return ProductService(supabaseService: ref.watch(supabaseServiceProvider));
});

final stockServiceProvider = Provider<StockService>((ref) {
  return StockService(supabaseService: ref.watch(supabaseServiceProvider));
});

final restockServiceProvider = Provider<RestockService>((ref) {
  return RestockService(
    supabaseService: ref.watch(supabaseServiceProvider),
    stockService: ref.watch(stockServiceProvider),
  );
});

final damagedStockServiceProvider = Provider<DamagedStockService>((ref) {
  return DamagedStockService(
    supabaseService: ref.watch(supabaseServiceProvider),
    stockService: ref.watch(stockServiceProvider),
  );
});

final transactionServiceProvider = Provider<TransactionService>((ref) {
  return TransactionService(
    supabaseService: ref.watch(supabaseServiceProvider),
    stockService: ref.watch(stockServiceProvider),
  );
});
