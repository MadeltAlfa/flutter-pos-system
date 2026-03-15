import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/product/get_all_products.dart';
import '../../domain/usecases/product/create_product.dart';
import '../../domain/usecases/product/update_product.dart';
import '../../domain/usecases/product/delete_product.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../data/datasources/local/product_local_datasource.dart';
import '../../data/datasources/local/database_helper.dart';
import '../../core/usecases/usecase.dart'; // Import NoParams
import '../../core/error/failures.dart'; // Import Failure

// --- Providers untuk Dependencies ---

// Database Helper
final databaseHelperProvider = Provider((ref) => DatabaseHelper());

// Data Sources
final productLocalDataSourceProvider = Provider(
  (ref) => ProductLocalDataSourceImpl(
    databaseHelper: ref.read(databaseHelperProvider),
  ),
);

// Repositories
final productRepositoryProvider = Provider(
  (ref) => ProductRepositoryImpl(
    localDataSource: ref.read(productLocalDataSourceProvider),
  ),
);

// Use Cases
final getAllProductsUseCaseProvider = Provider(
  (ref) => GetAllProducts(ref.read(productRepositoryProvider)),
);
final createProductUseCaseProvider = Provider(
  (ref) => CreateProduct(ref.read(productRepositoryProvider)),
);
final updateProductUseCaseProvider = Provider(
  (ref) => UpdateProduct(ref.read(productRepositoryProvider)),
);
final deleteProductUseCaseProvider = Provider(
  (ref) => DeleteProduct(ref.read(productRepositoryProvider)),
);

// --- Product State Notifier ---

class ProductNotifier extends StateNotifier<AsyncValue<List<Product>>> {
  final GetAllProducts _getAllProducts;
  final CreateProduct _createProduct;
  final UpdateProduct _updateProduct;
  final DeleteProduct _deleteProduct;

  ProductNotifier(
    this._getAllProducts,
    this._createProduct,
    this._updateProduct,
    this._deleteProduct,
  ) : super(const AsyncValue.loading()) {
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    state = const AsyncValue.loading();
    final result = await _getAllProducts(NoParams());
    result.fold(
      (failure) => state = AsyncValue.error(
        _mapFailureToMessage(failure),
        StackTrace.current,
      ),
      (products) => state = AsyncValue.data(products),
    );
  }

  Future<void> addProduct(Product product) async {
    // Optimistic UI update (opsional, bisa juga menunggu hasil dari repository)
    // final previousState = state;
    // state = AsyncValue.data([...(state.value ?? []), product]);

    final result = await _createProduct(product);
    result.fold(
      (failure) {
        // Jika gagal, kembalikan state sebelumnya atau tampilkan error
        // state = previousState;
        state = AsyncValue.error(
          _mapFailureToMessage(failure),
          StackTrace.current,
        );
      },
      (newProduct) {
        state.whenData((products) {
          state = AsyncValue.data([...products, newProduct]);
        });
      },
    );
  }

  Future<void> editProduct(Product product) async {
    final result = await _updateProduct(product);
    result.fold(
      (failure) => state = AsyncValue.error(
        _mapFailureToMessage(failure),
        StackTrace.current,
      ),
      (_) {
        state.whenData((products) {
          state = AsyncValue.data([
            for (final p in products)
              if (p.id == product.id) product else p,
          ]);
        });
      },
    );
  }

  Future<void> removeProduct(int id) async {
    final result = await _deleteProduct(id);
    result.fold(
      (failure) => state = AsyncValue.error(
        _mapFailureToMessage(failure),
        StackTrace.current,
      ),
      (_) {
        state.whenData((products) {
          state = AsyncValue.data(products.where((p) => p.id != id).toList());
        });
      },
    );
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure.runtimeType) {
      case DatabaseFailure:
        return 'Kesalahan Database: ${(failure as DatabaseFailure).message}';
      case CacheFailure:
        return 'Kesalahan Cache: ${(failure as CacheFailure).message}';
      case InvalidInputFailure:
        return 'Input Tidak Valid: ${(failure as InvalidInputFailure).message}';
      default:
        return 'Terjadi Kesalahan Tidak Diketahui';
    }
  }
}

// Provider untuk ProductNotifier
final productNotifierProvider =
    StateNotifierProvider<ProductNotifier, AsyncValue<List<Product>>>((ref) {
      return ProductNotifier(
        ref.read(getAllProductsUseCaseProvider),
        ref.read(createProductUseCaseProvider),
        ref.read(updateProductUseCaseProvider),
        ref.read(deleteProductUseCaseProvider),
      );
    });
