import 'package:dartz/dartz.dart';
import '../../repositories/product_repository.dart';
import '../../entities/product.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';

class UpdateProduct implements UseCase<void, Product> {
  final ProductRepository repository;

  UpdateProduct(this.repository);

  @override
  Future<Either<Failure, void>> call(Product product) async {
    return await repository.updateProduct(product);
  }
}
