import 'package:equatable/equatable.dart';

class TransactionItem extends Equatable {
  final int? id;
  final int transactionId;
  final int productId;
  final double soldPrice;
  final int quantity;

  const TransactionItem({
    this.id,
    required this.transactionId,
    required this.productId,
    required this.soldPrice,
    required this.quantity,
  });

  @override
  List<Object?> get props => [
    id,
    transactionId,
    productId,
    soldPrice,
    quantity,
  ];

  TransactionItem copyWith({
    int? id,
    int? transactionId,
    int? productId,
    double? soldPrice,
    int? quantity,
  }) {
    return TransactionItem(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      productId: productId ?? this.productId,
      soldPrice: soldPrice ?? this.soldPrice,
      quantity: quantity ?? this.quantity,
    );
  }
}
