// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TransactionItemImpl _$$TransactionItemImplFromJson(
        Map<String, dynamic> json) =>
    _$TransactionItemImpl(
      productName: json['productName'] as String,
      quantity: (json['quantity'] as num).toInt(),
      pricePerItem: (json['pricePerItem'] as num).toDouble(),
      totalPrice: (json['totalPrice'] as num).toDouble(),
    );

Map<String, dynamic> _$$TransactionItemImplToJson(
        _$TransactionItemImpl instance) =>
    <String, dynamic>{
      'productName': instance.productName,
      'quantity': instance.quantity,
      'pricePerItem': instance.pricePerItem,
      'totalPrice': instance.totalPrice,
    };

_$TransactionImpl _$$TransactionImplFromJson(Map<String, dynamic> json) =>
    _$TransactionImpl(
      id: json['id'] as String,
      transactionNumber: json['transactionNumber'] as String,
      transactionDate: DateTime.parse(json['transactionDate'] as String),
      cashierName: json['cashierName'] as String,
      paymentMethod: $enumDecode(_$PaymentMethodEnumMap, json['paymentMethod']),
      status: $enumDecode(_$TransactionStatusEnumMap, json['status']),
      items: (json['items'] as List<dynamic>)
          .map((e) => TransactionItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
    );

Map<String, dynamic> _$$TransactionImplToJson(_$TransactionImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'transactionNumber': instance.transactionNumber,
      'transactionDate': instance.transactionDate.toIso8601String(),
      'cashierName': instance.cashierName,
      'paymentMethod': _$PaymentMethodEnumMap[instance.paymentMethod]!,
      'status': _$TransactionStatusEnumMap[instance.status]!,
      'items': instance.items,
      'totalAmount': instance.totalAmount,
    };

const _$PaymentMethodEnumMap = {
  PaymentMethod.tunai: 'tunai',
  PaymentMethod.qris: 'qris',
};

const _$TransactionStatusEnumMap = {
  TransactionStatus.aktif: 'aktif',
  TransactionStatus.dibatalkan: 'dibatalkan',
};
