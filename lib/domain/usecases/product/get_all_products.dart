import 'package:dartz/dartz.dart';
import '../../repositories/product_repository.dart';
import '../../entities/product.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';

class GetAllProducts implements UseCase<List<Product>, NoParams> {
  final ProductRepository repository;

  GetAllProducts(this.repository);

  @override
  Future<Either<Failure, List<Product>>> call(NoParams params) async {
    return await repository.getAllProducts();
  }
}
