import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/network_info.dart';
import '../../data/datasources/local_data_source.dart';
import '../../data/datasources/remote_data_source.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/entities/product.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

final productRepositoryProvider = Provider((ref) {
  return ProductRepositoryImpl(
    remoteDataSource: RemoteDataSourceImpl(),
    localDataSource: LocalDataSourceImpl(),
    networkInfo: NetworkInfoImpl(Connectivity()),
  );
});

enum ProductStatus { loading, success, empty, error, offline }

class ProductState {
  final List<Product> products;
  final ProductStatus status;
  final bool hasMore;
  final int page;
  final String search;

  ProductState({
    this.products = const [],
    this.status = ProductStatus.loading,
    this.hasMore = true,
    this.page = 1,
    this.search = '',
  });

  ProductState copyWith({
    List<Product>? products,
    ProductStatus? status,
    bool? hasMore,
    int? page,
    String? search,
  }) {
    return ProductState(
      products: products ?? this.products,
      status: status ?? this.status,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      search: search ?? this.search,
    );
  }
}



class ProductNotifier extends StateNotifier<ProductState> {
  final ProductRepositoryImpl repository;
  static const limit = 10;
  bool _isFetching = false;

  ProductNotifier(this.repository) : super(ProductState()) {
    fetchProducts();
  }

  Future<void> fetchProducts({bool refresh = false, String? search}) async {
    // Prevent multiple parallel calls (covers initial load and pagination)
    if (_isFetching) return;

    try {
      // 🔄 Reset state on refresh or new search
      if (refresh || (search != null && search != state.search)) {
        state = state.copyWith(
          status: ProductStatus.loading,
          products: [],
          page: 1,
          hasMore: true,
          search: search ?? '',
        );
      } else if (state.products.isEmpty) {
        state = state.copyWith(status: ProductStatus.loading);
      }

      final int currentPage = state.page;

      _isFetching = true;
      final products = await repository.getProducts(
        page: currentPage,
        limit: limit,
        search: state.search,
      );

      if (products.isEmpty && state.products.isEmpty) {
        state = state.copyWith(
          status: ProductStatus.empty,
          products: [],
          hasMore: false,
        );
        return;
      }

      // Simple append - pagination ensures no duplicates
      final updatedProducts = [...state.products, ...products];

      state = state.copyWith(
        status: ProductStatus.success,
        products: updatedProducts,
        hasMore: products.length == limit,
        page: currentPage + 1,
      );

      // ✅ Cache the FULL list (not page-wise)
      await repository.cacheProducts(updatedProducts);

    } catch (e) {
      // 🔴 Offline → Load cache only (NO pagination)
      final cached = await repository.getCachedProducts();

      if (cached.isNotEmpty) {
        state = state.copyWith(
          status: ProductStatus.offline,
          products: cached,
          hasMore: false,
        );
      } else {
        state = state.copyWith(status: ProductStatus.error);
      }
    } finally {
      _isFetching = false;
    }
  }
}

final productProvider =
    StateNotifierProvider<ProductNotifier, ProductState>((ref) {
  return ProductNotifier(ref.read(productRepositoryProvider));
});
