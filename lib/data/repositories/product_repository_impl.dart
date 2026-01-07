import '../../core/network/network_info.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/local_data_source.dart';
import '../datasources/remote_data_source.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final RemoteDataSource remoteDataSource;
  final LocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
Future<List<Product>> getProducts({
  required int page,
  required int limit,
  String? search,
}) async {
  if (await networkInfo.isConnected) {
    final products = await remoteDataSource.fetchProducts(
      page: page,
      limit: limit,
      search: search,
    );

    return products; // ✅ No caching here
  } else {
    throw Exception("No Internet Connection");
  }
}


  @override
  Future<void> cacheProducts(List<Product> products) async {
    await localDataSource.cacheProducts(
      products.map((e) => ProductModel(id: e.id, name: e.name, price: e.price)).toList(),
    );
  }

  @override
  Future<List<Product>> getCachedProducts() async {
    return await localDataSource.getCachedProducts();
  }
}
