import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction_model.freezed.dart';
part 'transaction_model.g.dart';

enum PaymentMethod {
  @JsonValue('tunai')
  tunai,
  @JsonValue('qris')
  qris,
}

enum TransactionStatus {
  @JsonValue('aktif')
  aktif,
  @JsonValue('dibatalkan')
  dibatalkan,
}

@freezed
class TransactionItem with _$TransactionItem {
  const factory TransactionItem({
    required String productName,
    required int quantity,
    required double pricePerItem,
    required double totalPrice,
  }) = _TransactionItem;

  factory TransactionItem.fromJson(Map<String, dynamic> json) =>
      _$TransactionItemFromJson(json);
}

@freezed
class Transaction with _$Transaction {
  const factory Transaction({
    required String id,
    required String transactionNumber,
    required DateTime transactionDate,
    required String cashierName,
    required PaymentMethod paymentMethod,
    required TransactionStatus status,
    required List<TransactionItem> items,
    required double totalAmount,
  }) = _Transaction;

  factory Transaction.fromJson(Map<String, dynamic> json) =>
      _$TransactionFromJson(json);
}
