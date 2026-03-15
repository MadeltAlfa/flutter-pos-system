import '../../domain/entities/transaction.dart';

class TransactionModel extends Transaction {
  const TransactionModel({
    int? id,
    required double totalPrice,
    required double totalProfit,
    required double discountAmount,
    required String dateTime,
  }) : super(
         id: id,
         totalPrice: totalPrice,
         totalProfit: totalProfit,
         discountAmount: discountAmount,
         dateTime: dateTime,
       );

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      totalPrice: json['total_price'] is int
          ? (json['total_price'] as int).toDouble()
          : json['total_price'],
      totalProfit: json['total_profit'] is int
          ? (json['total_profit'] as int).toDouble()
          : json['total_profit'],
      discountAmount: json['discount_amount'] is int
          ? (json['discount_amount'] as int).toDouble()
          : json['discount_amount'],
      dateTime: json['date_time'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'total_price': totalPrice,
      'total_profit': totalProfit,
      'discount_amount': discountAmount,
      'date_time': dateTime,
    };
  }

  factory TransactionModel.fromEntity(Transaction transaction) {
    return TransactionModel(
      id: transaction.id,
      totalPrice: transaction.totalPrice,
      totalProfit: transaction.totalProfit,
      discountAmount: transaction.discountAmount,
      dateTime: transaction.dateTime,
    );
  }

  TransactionModel copyWith({
    int? id,
    double? totalPrice,
    double? totalProfit,
    double? discountAmount,
    String? dateTime,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      totalPrice: totalPrice ?? this.totalPrice,
      totalProfit: totalProfit ?? this.totalProfit,
      discountAmount: discountAmount ?? this.discountAmount,
      dateTime: dateTime ?? this.dateTime,
    );
  }
}
