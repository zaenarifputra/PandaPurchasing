import 'package:freezed_annotation/freezed_annotation.dart';

part 'stock_model.freezed.dart';
part 'stock_model.g.dart';

/// Stock Status Enum
enum StockStatus {
  @JsonValue('aman')
  aman('Aman'),
  @JsonValue('menipis')
  menipis('Menipis'),
  @JsonValue('kritis')
  kritis('Kritis');

  final String displayName;
  const StockStatus(this.displayName);
}

/// Stock Unit Enum
enum StockUnit {
  @JsonValue('kg')
  kg('kg'),
  @JsonValue('pcs')
  pcs('pcs'),
  @JsonValue('liter')
  liter('liter'),
  @JsonValue('botol')
  botol('botol'),
  @JsonValue('porsi')
  porsi('porsi'),
  @JsonValue('pack')
  pack('pack');

  final String displayName;
  const StockUnit(this.displayName);
}

/// Stock Item Model
@freezed
class StockItem with _$StockItem {
  const factory StockItem({
    required String id,
    required String name,
    required int currentQuantity,
    required int minThreshold, // untuk status kritis
    required int maxThreshold, // untuk status aman
    required StockUnit unit,
    String? category,
    String? imageUrl,
    DateTime? lastRestockDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _StockItem;

  factory StockItem.fromJson(Map<String, dynamic> json) =>
      _$StockItemFromJson(json);
}

/// Helper extension untuk StockItem
extension StockItemX on StockItem {
  /// Calculate stock status based on thresholds
  StockStatus get status {
    if (currentQuantity <= minThreshold) {
      return StockStatus.kritis;
    } else if (currentQuantity <= (minThreshold + maxThreshold) / 2) {
      return StockStatus.menipis;
    } else {
      return StockStatus.aman;
    }
  }

  /// Check if stock is critical
  bool get isCritical => status == StockStatus.kritis;

  /// Check if stock is low
  bool get isLow => status == StockStatus.menipis;

  /// Check if stock is safe
  bool get isSafe => status == StockStatus.aman;

  /// Get percentage of current stock vs max threshold
  double get stockPercentage {
    if (maxThreshold == 0) return 0;
    return (currentQuantity / maxThreshold * 100).clamp(0, 100);
  }

  /// Days since last restock
  int? get daysSinceRestock {
    if (lastRestockDate == null) return null;
    return DateTime.now().difference(lastRestockDate!).inDays;
  }
}

/// Restock History Model
@freezed
class RestockHistory with _$RestockHistory {
  const factory RestockHistory({
    required String id,
    required String stockItemId,
    required String stockItemName,
    required int quantity,
    required StockUnit unit,
    required DateTime restockDate,
    required String recordedBy, // user ID
    required String recordedByName,
    String? notes,
    String? supplier,
    int? cost, // optional: biaya restock
  }) = _RestockHistory;

  factory RestockHistory.fromJson(Map<String, dynamic> json) =>
      _$RestockHistoryFromJson(json);
}

/// Damaged Stock Model
@freezed
class DamagedStock with _$DamagedStock {
  const factory DamagedStock({
    required String id,
    required String stockItemId,
    required String stockItemName,
    required int quantity,
    required StockUnit unit,
    required DamageCategory category,
    required DateTime reportDate,
    required String reportedBy, // user ID
    required String reportedByName,
    String? notes,
    String? imageUrl,
  }) = _DamagedStock;

  factory DamagedStock.fromJson(Map<String, dynamic> json) =>
      _$DamagedStockFromJson(json);
}

/// Damage Category Enum
enum DamageCategory {
  @JsonValue('pecah')
  pecah('Pecah'),
  @JsonValue('tumpah')
  tumpah('Tumpah'),
  @JsonValue('kadaluarsa')
  kadaluarsa('Kadaluarsa'),
  @JsonValue('rusak')
  rusak('Rusak'),
  @JsonValue('lainnya')
  lainnya('Lainnya');

  final String displayName;
  const DamageCategory(this.displayName);
}
