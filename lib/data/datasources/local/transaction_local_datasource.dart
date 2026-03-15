import 'package:sqflite/sqflite.dart';
import '../../../core/error/exceptions.dart';
import '../../models/transaction_model.dart';
import '../../models/transaction_item_model.dart';
import 'database_helper.dart';
import 'package:intl/intl.dart';

abstract class TransactionLocalDataSource {
  Future<TransactionModel> createTransaction(
    TransactionModel transaction,
    List<TransactionItemModel> items,
  );
  Future<List<TransactionModel>> getAllTransactions();
  Future<List<TransactionModel>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  );
  Future<double> getTotalSalesForDate(DateTime date);
  Future<double> getTotalSalesForMonth(DateTime month);
  Future<double> getTotalProfitForDate(DateTime date);
  Future<double> getTotalProfitForMonth(DateTime month);
}

class TransactionLocalDataSourceImpl implements TransactionLocalDataSource {
  final DatabaseHelper databaseHelper;

  TransactionLocalDataSourceImpl({required this.databaseHelper});

  @override
  Future<TransactionModel> createTransaction(
    TransactionModel transaction,
    List<TransactionItemModel> items,
  ) async {
    final db = await databaseHelper.database;
    return await db.transaction((txn) async {
      // 1. Insert Transaction
      final transactionId = await txn.insert(
        'transactions',
        transaction.toJson()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // 2. Insert Transaction Items & Update Product Stock
      for (var item in items) {
        await txn.insert(
          'transaction_items',
          item.toJson()
            ..['transaction_id'] = transactionId
            ..remove('id'),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        // Kurangi stok produk
        final rowsAffected = await txn.rawUpdate(
          'UPDATE products SET stock = stock - ? WHERE id = ?',
          [item.quantity, item.productId],
        );

        if (rowsAffected == 0) {
          throw CacheException(
            'Failed to update stock for product ID ${item.productId}',
          );
        }
      }
      return transaction.copyWith(id: transactionId);
    });
  }

  @override
  Future<List<TransactionModel>> getAllTransactions() async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      orderBy: 'date_time DESC',
    );
    return List.generate(maps.length, (i) {
      return TransactionModel.fromJson(maps[i]);
    });
  }

  @override
  Future<List<TransactionModel>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await databaseHelper.database;
    final String start = DateFormat('yyyy-MM-dd 00:00:00').format(startDate);
    final String end = DateFormat('yyyy-MM-dd 23:59:59').format(endDate);

    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      where: 'date_time BETWEEN ? AND ?',
      whereArgs: [start, end],
      orderBy: 'date_time DESC',
    );
    return List.generate(maps.length, (i) {
      return TransactionModel.fromJson(maps[i]);
    });
  }

  @override
  Future<double> getTotalSalesForDate(DateTime date) async {
    final db = await databaseHelper.database;
    final String dateString = DateFormat('yyyy-MM-dd').format(date);
    final List<Map<String, dynamic>> result = await db.rawQuery(
      "SELECT SUM(total_price) as total FROM transactions WHERE DATE(date_time) = ?",
      [dateString],
    );
    return result.first['total'] as double? ?? 0.0;
  }

  @override
  Future<double> getTotalSalesForMonth(DateTime month) async {
    final db = await databaseHelper.database;
    final String monthString = DateFormat('yyyy-MM').format(month);
    final List<Map<String, dynamic>> result = await db.rawQuery(
      "SELECT SUM(total_price) as total FROM transactions WHERE STRFTIME('%Y-%m', date_time) = ?",
      [monthString],
    );
    return result.first['total'] as double? ?? 0.0;
  }

  @override
  Future<double> getTotalProfitForDate(DateTime date) async {
    final db = await databaseHelper.database;
    final String dateString = DateFormat('yyyy-MM-dd').format(date);
    final List<Map<String, dynamic>> result = await db.rawQuery(
      "SELECT SUM(total_profit) as total FROM transactions WHERE DATE(date_time) = ?",
      [dateString],
    );
    return result.first['total'] as double? ?? 0.0;
  }

  @override
  Future<double> getTotalProfitForMonth(DateTime month) async {
    final db = await databaseHelper.database;
    final String monthString = DateFormat('yyyy-MM').format(month);
    final List<Map<String, dynamic>> result = await db.rawQuery(
      "SELECT SUM(total_profit) as total FROM transactions WHERE STRFTIME('%Y-%m', date_time) = ?",
      [monthString],
    );
    return result.first['total'] as double? ?? 0.0;
  }
}
