import 'package:dartz/dartz.dart';
import '../../repositories/transaction_repository.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import 'package:equatable/equatable.dart';

class GetMonthlySales implements UseCase<double, DateTimeParams> {
  final TransactionRepository repository;

  GetMonthlySales(this.repository);

  @override
  Future<Either<Failure, double>> call(DateTimeParams params) async {
    return await repository.getTotalSalesForMonth(params.date);
  }
}

