import 'package:dartz/dartz.dart';
import '../../repositories/transaction_repository.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import 'package:equatable/equatable.dart'; // From get_daily_sales.dart

// Reuse DateTimeParams from get_daily_sales.dart
// class DateTimeParams extends Equatable {
//   final DateTime date;
//
//   const DateTimeParams({required this.date});
//
//   @override
//   List<Object> get props => [date];
// }

class GetMonthlyProfit implements UseCase<double, DateTimeParams> {
  final TransactionRepository repository;

  GetMonthlyProfit(this.repository);

  @override
  Future<Either<Failure, double>> call(DateTimeParams params) async {
    return await repository.getTotalProfitForMonth(params.date);
  }
}
