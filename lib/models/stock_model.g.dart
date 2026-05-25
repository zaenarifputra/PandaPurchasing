// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$StockItemImpl _$$StockItemImplFromJson(Map<String, dynamic> json) =>
    _$StockItemImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      currentQuantity: (json['currentQuantity'] as num).toInt(),
      minThreshold: (json['minThreshold'] as num).toInt(),
      maxThreshold: (json['maxThreshold'] as num).toInt(),
      unit: $enumDecode(_$StockUnitEnumMap, json['unit']),
      category: json['category'] as String?,
      imageUrl: json['imageUrl'] as String?,
      lastRestockDate: json['lastRestockDate'] == null
          ? null
          : DateTime.parse(json['lastRestockDate'] as String),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$StockItemImplToJson(_$StockItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'currentQuantity': instance.currentQuantity,
      'minThreshold': instance.minThreshold,
      'maxThreshold': instance.maxThreshold,
      'unit': _$StockUnitEnumMap[instance.unit]!,
      'category': instance.category,
      'imageUrl': instance.imageUrl,
      'lastRestockDate': instance.lastRestockDate?.toIso8601String(),
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };

const _$StockUnitEnumMap = {
  StockUnit.kg: 'kg',
  StockUnit.pcs: 'pcs',
  StockUnit.liter: 'liter',
  StockUnit.botol: 'botol',
  StockUnit.porsi: 'porsi',
  StockUnit.pack: 'pack',
};

_$RestockHistoryImpl _$$RestockHistoryImplFromJson(Map<String, dynamic> json) =>
    _$RestockHistoryImpl(
      id: json['id'] as String,
      stockItemId: json['stockItemId'] as String,
      stockItemName: json['stockItemName'] as String,
      quantity: (json['quantity'] as num).toInt(),
      unit: $enumDecode(_$StockUnitEnumMap, json['unit']),
      restockDate: DateTime.parse(json['restockDate'] as String),
      recordedBy: json['recordedBy'] as String,
      recordedByName: json['recordedByName'] as String,
      notes: json['notes'] as String?,
      supplier: json['supplier'] as String?,
      cost: (json['cost'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$RestockHistoryImplToJson(
        _$RestockHistoryImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'stockItemId': instance.stockItemId,
      'stockItemName': instance.stockItemName,
      'quantity': instance.quantity,
      'unit': _$StockUnitEnumMap[instance.unit]!,
      'restockDate': instance.restockDate.toIso8601String(),
      'recordedBy': instance.recordedBy,
      'recordedByName': instance.recordedByName,
      'notes': instance.notes,
      'supplier': instance.supplier,
      'cost': instance.cost,
    };

_$DamagedStockImpl _$$DamagedStockImplFromJson(Map<String, dynamic> json) =>
    _$DamagedStockImpl(
      id: json['id'] as String,
      stockItemId: json['stockItemId'] as String,
      stockItemName: json['stockItemName'] as String,
      quantity: (json['quantity'] as num).toInt(),
      unit: $enumDecode(_$StockUnitEnumMap, json['unit']),
      category: $enumDecode(_$DamageCategoryEnumMap, json['category']),
      reportDate: DateTime.parse(json['reportDate'] as String),
      reportedBy: json['reportedBy'] as String,
      reportedByName: json['reportedByName'] as String,
      notes: json['notes'] as String?,
      imageUrl: json['imageUrl'] as String?,
    );

Map<String, dynamic> _$$DamagedStockImplToJson(_$DamagedStockImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'stockItemId': instance.stockItemId,
      'stockItemName': instance.stockItemName,
      'quantity': instance.quantity,
      'unit': _$StockUnitEnumMap[instance.unit]!,
      'category': _$DamageCategoryEnumMap[instance.category]!,
      'reportDate': instance.reportDate.toIso8601String(),
      'reportedBy': instance.reportedBy,
      'reportedByName': instance.reportedByName,
      'notes': instance.notes,
      'imageUrl': instance.imageUrl,
    };

const _$DamageCategoryEnumMap = {
  DamageCategory.pecah: 'pecah',
  DamageCategory.tumpah: 'tumpah',
  DamageCategory.kadaluarsa: 'kadaluarsa',
  DamageCategory.rusak: 'rusak',
  DamageCategory.lainnya: 'lainnya',
};
