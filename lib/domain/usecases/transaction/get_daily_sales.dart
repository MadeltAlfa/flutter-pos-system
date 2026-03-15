import 'package:dartz/dartz.dart';
import '../../repositories/transaction_repository.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart'; // Import DateTimeParams dari sini

// Hapus definisi DateTimeParams jika ada di sini
// class DateTimeParams extends Equatable { ... }

class GetDailySales implements UseCase<double, DateTimeParams> {
  final TransactionRepository repository;

  GetDailySales(this.repository);

  @override
  Future<Either<Failure, double>> call(DateTimeParams params) async {
    return await repository.getTotalSalesForDate(params.date);
  }
}
