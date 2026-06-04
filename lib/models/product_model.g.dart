// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProductCategoryImpl _$$ProductCategoryImplFromJson(
        Map<String, dynamic> json) =>
    _$ProductCategoryImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      products: (json['products'] as List<dynamic>?)
              ?.map((e) => Product.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$ProductCategoryImplToJson(
        _$ProductCategoryImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'products': instance.products,
    };

_$ProductImpl _$$ProductImplFromJson(Map<String, dynamic> json) =>
    _$ProductImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      categoryId: json['categoryId'] as String,
      categoryName: json['categoryName'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toInt(),
      portionSize: (json['portionSize'] as num?)?.toInt() ?? 1,
      stockUnit: json['stockUnit'] as String? ?? 'pcs',
      stockCategory: json['stockCategory'] as String? ?? 'Dimsum',
      isAvailable: json['isAvailable'] as bool? ?? true,
      isMix: json['isMix'] as bool? ?? false,
      availableBahan: (json['availableBahan'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      imageUrl: json['imageUrl'] as String?,
    );

Map<String, dynamic> _$$ProductImplToJson(_$ProductImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'categoryId': instance.categoryId,
      'categoryName': instance.categoryName,
      'description': instance.description,
      'price': instance.price,
      'portionSize': instance.portionSize,
      'stockUnit': instance.stockUnit,
      'stockCategory': instance.stockCategory,
      'isAvailable': instance.isAvailable,
      'isMix': instance.isMix,
      'availableBahan': instance.availableBahan,
      'imageUrl': instance.imageUrl,
    };
