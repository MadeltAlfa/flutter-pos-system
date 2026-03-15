import 'package:equatable/equatable.dart';

class Transaction extends Equatable {
  final int? id;
  final double totalPrice;
  final double totalProfit;
  final double discountAmount;
  final String dateTime; // Format ISO 8601 string

  const Transaction({
    this.id,
    required this.totalPrice,
    required this.totalProfit,
    required this.discountAmount,
    required this.dateTime,
  });

  @override
  List<Object?> get props => [
    id,
    totalPrice,
    totalProfit,
    discountAmount,
    dateTime,
  ];

  Transaction copyWith({
    int? id,
    double? totalPrice,
    double? totalProfit,
    double? discountAmount,
    String? dateTime,
  }) {
    return Transaction(
      id: id ?? this.id,
      totalPrice: totalPrice ?? this.totalPrice,
      totalProfit: totalProfit ?? this.totalProfit,
      discountAmount: discountAmount ?? this.discountAmount,
      dateTime: dateTime ?? this.dateTime,
    );
  }
}
