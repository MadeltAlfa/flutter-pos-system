import 'package:dartz/dartz.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transaction_item.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/local/transaction_local_datasource.dart';
import '../models/transaction_model.dart';
import '../models/transaction_item_model.dart';
import '../../core/error/failures.dart';
import '../../core/error/exceptions.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionLocalDataSource localDataSource;

  TransactionRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, Transaction>> createTransaction(
    Transaction transaction,
    List<TransactionItem> items,
  ) async {
    try {
      final transactionModel = TransactionModel.fromEntity(transaction);
      final itemModels = items
          .map((item) => TransactionItemModel.fromEntity(item))
          .toList();
      final newTransaction = await localDataSource.createTransaction(
        transactionModel,
        itemModels,
      );
      return Right(newTransaction);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(
        DatabaseFailure('Failed to create transaction: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, List<Transaction>>> getAllTransactions() async {
    try {
      final transactionModels = await localDataSource.getAllTransactions();
      return Right(transactionModels);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(
        DatabaseFailure('Failed to get all transactions: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, List<Transaction>>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final transactionModels = await localDataSource
          .getTransactionsByDateRange(startDate, endDate);
      return Right(transactionModels);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(
        DatabaseFailure(
          'Failed to get transactions by date range: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, double>> getTotalSalesForDate(DateTime date) async {
    try {
      final totalSales = await localDataSource.getTotalSalesForDate(date);
      return Right(totalSales);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(
        DatabaseFailure('Failed to get total sales for date: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, double>> getTotalSalesForMonth(DateTime month) async {
    try {
      final totalSales = await localDataSource.getTotalSalesForMonth(month);
      return Right(totalSales);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(
        DatabaseFailure('Failed to get total sales for month: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, double>> getTotalProfitForDate(DateTime date) async {
    try {
      final totalProfit = await localDataSource.getTotalProfitForDate(date);
      return Right(totalProfit);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(
        DatabaseFailure('Failed to get total profit for date: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, double>> getTotalProfitForMonth(DateTime month) async {
    try {
      final totalProfit = await localDataSource.getTotalProfitForMonth(month);
      return Right(totalProfit);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(
        DatabaseFailure(
          'Failed to get total profit for month: ${e.toString()}',
        ),
      );
    }
  }
}
