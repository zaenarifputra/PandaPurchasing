import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction_model.freezed.dart';
part 'transaction_model.g.dart';

/// Payment Method Enum
enum PaymentMethod {
  @JsonValue('tunai')
  tunai('Tunai'),
  @JsonValue('qris')
  qris('QRIS');

  final String displayName;
  const PaymentMethod(this.displayName);
}

/// Transaction Status Enum
enum TransactionStatus {
  @JsonValue('aktif')
  aktif('Aktif'),
  @JsonValue('dibatalkan')
  dibatalkan('Dibatalkan');

  final String displayName;
  const TransactionStatus(this.displayName);
}

/// Transaction Item Model
@freezed
class TransactionItem with _$TransactionItem {
  const factory TransactionItem({
    required String productId,
    required String productName,
    required int quantity,
    required int pricePerItem,
    @Default([]) List<String> selectedBahan, // untuk mix products
    String? catatan,
  }) = _TransactionItem;

  factory TransactionItem.fromJson(Map<String, dynamic> json) =>
      _$TransactionItemFromJson(json);
}

/// Helper extension untuk TransactionItem
extension TransactionItemX on TransactionItem {
  int get totalPrice => pricePerItem * quantity;
}

/// Transaction Model
@freezed
class Transaction with _$Transaction {
  const factory Transaction({
    required String id,
    required String transactionNumber,
    required DateTime transactionDate,
    required String cashierId,
    required String cashierName,
    required PaymentMethod paymentMethod,
    required TransactionStatus status,
    required List<TransactionItem> items,
    String? notes,
  }) = _Transaction;

  factory Transaction.fromJson(Map<String, dynamic> json) =>
      _$TransactionFromJson(json);
}

/// Helper extension untuk Transaction
extension TransactionX on Transaction {
  int get totalAmount => items.fold(0, (sum, item) => sum + item.totalPrice);

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  bool get isActive => status == TransactionStatus.aktif;

  bool get isCancelled => status == TransactionStatus.dibatalkan;
}
