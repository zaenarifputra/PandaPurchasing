// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TransactionItemImpl _$$TransactionItemImplFromJson(
        Map<String, dynamic> json) =>
    _$TransactionItemImpl(
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      quantity: (json['quantity'] as num).toInt(),
      pricePerItem: (json['pricePerItem'] as num).toInt(),
      selectedBahan: (json['selectedBahan'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      catatan: json['catatan'] as String?,
    );

Map<String, dynamic> _$$TransactionItemImplToJson(
        _$TransactionItemImpl instance) =>
    <String, dynamic>{
      'productId': instance.productId,
      'productName': instance.productName,
      'quantity': instance.quantity,
      'pricePerItem': instance.pricePerItem,
      'selectedBahan': instance.selectedBahan,
      'catatan': instance.catatan,
    };

_$TransactionImpl _$$TransactionImplFromJson(Map<String, dynamic> json) =>
    _$TransactionImpl(
      id: json['id'] as String,
      transactionNumber: json['transactionNumber'] as String,
      transactionDate: DateTime.parse(json['transactionDate'] as String),
      cashierId: json['cashierId'] as String,
      cashierName: json['cashierName'] as String,
      paymentMethod: $enumDecode(_$PaymentMethodEnumMap, json['paymentMethod']),
      status: $enumDecode(_$TransactionStatusEnumMap, json['status']),
      items: (json['items'] as List<dynamic>)
          .map((e) => TransactionItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$$TransactionImplToJson(_$TransactionImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'transactionNumber': instance.transactionNumber,
      'transactionDate': instance.transactionDate.toIso8601String(),
      'cashierId': instance.cashierId,
      'cashierName': instance.cashierName,
      'paymentMethod': _$PaymentMethodEnumMap[instance.paymentMethod]!,
      'status': _$TransactionStatusEnumMap[instance.status]!,
      'items': instance.items,
      'notes': instance.notes,
    };

const _$PaymentMethodEnumMap = {
  PaymentMethod.tunai: 'tunai',
  PaymentMethod.qris: 'qris',
};

const _$TransactionStatusEnumMap = {
  TransactionStatus.aktif: 'aktif',
  TransactionStatus.dibatalkan: 'dibatalkan',
};
