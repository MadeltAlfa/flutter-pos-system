import '../../domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    int? id,
    required String name,
    required double costPrice,
    required double sellingPrice,
    required int stock,
    required String buyDate,
    String? expiredDate,
    String? imagePath,
  }) : super(
         id: id,
         name: name,
         costPrice: costPrice,
         sellingPrice: sellingPrice,
         stock: stock,
         buyDate: buyDate,
         expiredDate: expiredDate,
         imagePath: imagePath,
       );

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      name: json['name'],
      costPrice: json['cost_price'] is int
          ? (json['cost_price'] as int).toDouble()
          : json['cost_price'],
      sellingPrice: json['selling_price'] is int
          ? (json['selling_price'] as int).toDouble()
          : json['selling_price'],
      stock: json['stock'],
      buyDate: json['buy_date'],
      expiredDate: json['expired_date'],
      imagePath: json['image_path'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'cost_price': costPrice,
      'selling_price': sellingPrice,
      'stock': stock,
      'buy_date': buyDate,
      'expired_date': expiredDate,
      'image_path': imagePath,
    };
  }

  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      name: product.name,
      costPrice: product.costPrice,
      sellingPrice: product.sellingPrice,
      stock: product.stock,
      buyDate: product.buyDate,
      expiredDate: product.expiredDate,
      imagePath: product.imagePath,
    );
  }

  ProductModel copyWith({
    int? id,
    String? name,
    double? costPrice,
    double? sellingPrice,
    int? stock,
    String? buyDate,
    String? expiredDate,
    String? imagePath,
  }) {
    return ProductModel(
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
