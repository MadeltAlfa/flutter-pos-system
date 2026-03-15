import 'package:dartz/dartz.dart';
import '../../repositories/transaction_repository.dart';
import '../../entities/transaction.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import 'package:equatable/equatable.dart';

class GetTransactionsByDateRange
    implements UseCase<List<Transaction>, DateRangeParams> {
  final TransactionRepository repository;

  GetTransactionsByDateRange(this.repository);

  @override
  Future<Either<Failure, List<Transaction>>> call(
    DateRangeParams params,
  ) async {
    return await repository.getTransactionsByDateRange(
      params.startDate,
      params.endDate,
    );
  }
}
