import '../../domain/entities/transaction_item.dart';

class TransactionItemModel extends TransactionItem {
  const TransactionItemModel({
    int? id,
    required int transactionId,
    required int productId,
    required double soldPrice,
    required int quantity,
  }) : super(
         id: id,
         transactionId: transactionId,
         productId: productId,
         soldPrice: soldPrice,
         quantity: quantity,
       );

  factory TransactionItemModel.fromJson(Map<String, dynamic> json) {
    return TransactionItemModel(
      id: json['id'],
      transactionId: json['transaction_id'],
      productId: json['product_id'],
      soldPrice: json['sold_price'] is int
          ? (json['sold_price'] as int).toDouble()
          : json['sold_price'],
      quantity: json['quantity'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transaction_id': transactionId,
      'product_id': productId,
      'sold_price': soldPrice,
      'quantity': quantity,
    };
  }

  factory TransactionItemModel.fromEntity(TransactionItem item) {
    return TransactionItemModel(
      id: item.id,
      transactionId: item.transactionId,
      productId: item.productId,
      soldPrice: item.soldPrice,
      quantity: item.quantity,
    );
  }

  TransactionItemModel copyWith({
    int? id,
    int? transactionId,
    int? productId,
    double? soldPrice,
    int? quantity,
  }) {
    return TransactionItemModel(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      productId: productId ?? this.productId,
      soldPrice: soldPrice ?? this.soldPrice,
      quantity: quantity ?? this.quantity,
    );
  }
}
