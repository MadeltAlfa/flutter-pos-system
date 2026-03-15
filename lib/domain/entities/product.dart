import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int? id;
  final String name;
  final double costPrice;
  final double sellingPrice;
  final int stock;
  final String buyDate; // Format ISO 8601 string
  final String? expiredDate; // Format ISO 8601 string
  final String? imagePath; // Path lokal gambar

  const Product({
    this.id,
    required this.name,
    required this.costPrice,
    required this.sellingPrice,
    required this.stock,
    required this.buyDate,
    this.expiredDate,
    this.imagePath,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    costPrice,
    sellingPrice,
    stock,
    buyDate,
    expiredDate,
    imagePath,
  ];

  Product copyWith({
    int? id,
    String? name,
    double? costPrice,
    double? sellingPrice,
    int? stock,
    String? buyDate,
    String? expiredDate,
    String? imagePath,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      costPrice: costPrice ?? this.costPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      stock: stock ?? this.stock,
      buyDate: buyDate ?? this.buyDate,
      expiredDate: expiredDate ?? this.expiredDate,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}
