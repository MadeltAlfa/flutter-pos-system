import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../error/failures.dart';

abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

class NoParams extends Equatable {
  @override
  List<Object?> get props => [];
}

// Pindahkan definisi DateTimeParams ke sini
class DateTimeParams extends Equatable {
  final DateTime date;

  const DateTimeParams({required this.date});

  @override
  List<Object> get props => [date];
}

class DateRangeParams extends Equatable {
  final DateTime startDate;
  final DateTime endDate;

  const DateRangeParams({required this.startDate, required this.endDate});

  @override
  List<Object> get props => [startDate, endDate];
}
