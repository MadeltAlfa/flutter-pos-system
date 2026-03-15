import 'package:dartz/dartz.dart';
import '../entities/transaction.dart';
import '../entities/transaction_item.dart';
import '../../core/error/failures.dart';

abstract class TransactionRepository {
  Future<Either<Failure, Transaction>> createTransaction(
    Transaction transaction,
    List<TransactionItem> items,
  );
  Future<Either<Failure, List<Transaction>>> getAllTransactions();
  Future<Either<Failure, List<Transaction>>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  );
  Future<Either<Failure, double>> getTotalSalesForDate(DateTime date);
  Future<Either<Failure, double>> getTotalSalesForMonth(DateTime month);
  Future<Either<Failure, double>> getTotalProfitForDate(DateTime date);
  Future<Either<Failure, double>> getTotalProfitForMonth(DateTime month);
}
