import 'package:sqflite/sqflite.dart';
import 'package:collection/collection.dart';
import '../../../core/error/exceptions.dart';
import '../../models/product_model.dart';
import 'database_helper.dart';

abstract class ProductLocalDataSource {
  Future<List<ProductModel>> getAllProducts();
  Future<ProductModel> getProductById(int id);
  Future<ProductModel> createProduct(ProductModel product);
  Future<void> updateProduct(ProductModel product);
  Future<void> deleteProduct(int id);
  Future<void> updateProductStock(int productId, int quantityChange);
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  final DatabaseHelper databaseHelper;

  ProductLocalDataSourceImpl({required this.databaseHelper});

  @override
  Future<List<ProductModel>> getAllProducts() async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('products');
    return List.generate(maps.length, (i) {
      return ProductModel.fromJson(maps[i]);
    });
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return ProductModel.fromJson(maps.first);
    } else {
      throw CacheException('Product with ID $id not found');
    }
  }

  @override
  Future<ProductModel> createProduct(ProductModel product) async {
    final db = await databaseHelper.database;
    final id = await db.insert(
      'products',
      product.toJson()..remove('id'), // id akan di-generate oleh DB
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return product.copyWith(id: id); // Kembalikan produk dengan ID yang baru
  }

  @override
  Future<void> updateProduct(ProductModel product) async {
    final db = await databaseHelper.database;
    final rowsAffected = await db.update(
      'products',
      product.toJson(),
      where: 'id = ?',
      whereArgs: [product.id],
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    if (rowsAffected == 0) {
      throw CacheException('Could not update product with ID ${product.id}');
    }
  }

  @override
  Future<void> deleteProduct(int id) async {
    final db = await databaseHelper.database;
    final rowsAffected = await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (rowsAffected == 0) {
      throw CacheException('Could not delete product with ID $id');
    }
  }

  @override
  Future<void> updateProductStock(int productId, int quantityChange) async {
    final db = await databaseHelper.database;
    final rowsAffected = await db.rawUpdate(
      'UPDATE products SET stock = stock + ? WHERE id = ?',
      [quantityChange, productId],
    );
    if (rowsAffected == 0) {
      throw CacheException(
        'Could not update stock for product with ID $productId',
      );
    }
  }
}
