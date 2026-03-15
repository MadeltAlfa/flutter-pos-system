import 'package:dartz/dartz.dart';
import '../../repositories/transaction_repository.dart';
import '../../entities/transaction.dart';
import '../../entities/transaction_item.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import 'package:equatable/equatable.dart';

class CreateTransaction
    implements UseCase<Transaction, CreateTransactionParams> {
  final TransactionRepository repository;

  CreateTransaction(this.repository);

  @override
  Future<Either<Failure, Transaction>> call(
    CreateTransactionParams params,
  ) async {
    return await repository.createTransaction(params.transaction, params.items);
  }
}

class CreateTransactionParams extends Equatable {
  final Transaction transaction;
  final List<TransactionItem> items;

  const CreateTransactionParams({
    required this.transaction,
    required this.items,
  });

  @override
  List<Object> get props => [transaction, items];
}
