import '../models/product_model.dart';

abstract class RemoteDataSource {
  Future<List<ProductModel>> fetchProducts({
    required int page,
    required int limit,
    String? search,
  });
}

class RemoteDataSourceImpl implements RemoteDataSource {
  @override
  Future<List<ProductModel>> fetchProducts({
    required int page,
    required int limit,
    String? search,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    List<ProductModel> allProducts = List.generate(100, (index) {
      return ProductModel(
        id: index + 1,
        name: "Product ${index + 1}",
        price: (index + 1) * 10.0,
      );
    });

    if (search != null && search.isNotEmpty) {
      allProducts = allProducts
          .where((p) => p.name.toLowerCase().contains(search.toLowerCase()))
          .toList();
    }

    final start = (page - 1) * limit;
    final end = start + limit;

    if (start >= allProducts.length) return [];

    return allProducts.sublist(
      start,
      end > allProducts.length ? allProducts.length : end,
    );
  }
}
