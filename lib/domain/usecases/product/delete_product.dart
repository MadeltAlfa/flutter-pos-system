import 'package:dartz/dartz.dart';
import '../../repositories/product_repository.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';

class DeleteProduct implements UseCase<void, int> {
  final ProductRepository repository;

  DeleteProduct(this.repository);

  @override
  Future<Either<Failure, void>> call(int productId) async {
    return await repository.deleteProduct(productId);
  }
}
