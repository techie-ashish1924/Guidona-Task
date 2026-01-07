import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/debounce.dart';
import '../providers/product_provider.dart';

class ProductListPage extends ConsumerStatefulWidget {
  const ProductListPage({super.key});

  @override
  ConsumerState<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends ConsumerState<ProductListPage> {
  final _controller = ScrollController();
  final _searchController = TextEditingController();
  final _debouncer = Debouncer();
  bool _isLoadingMore = false; // Track pagination state in UI

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  void _onScroll() {
    if (_isLoadingMore) return; // Prevent multiple rapid calls
    
    final state = ref.read(productProvider);

    if (_controller.position.pixels >= _controller.position.maxScrollExtent - 200 &&
        state.hasMore &&
        state.status == ProductStatus.success) { // Only trigger when in success state
      
      _isLoadingMore = true;
      ref.read(productProvider.notifier).fetchProducts().then((_) {
        if (mounted) {
          _isLoadingMore = false;
        }
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    final state = ref.watch(productProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Products")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: "Search product...",
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                _debouncer.run(() {
                  ref
                      .read(productProvider.notifier)
                      .fetchProducts(refresh: true, search: value);
                });
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref
                  .read(productProvider.notifier)
                  .fetchProducts(refresh: true),
              child: _buildBody(state),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(state) {
    switch (state.status) {
      case ProductStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case ProductStatus.empty:
        return const Center(child: Text("No products found"));
      case ProductStatus.error:
        return const Center(child: Text("Something went wrong"));
      case ProductStatus.offline:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.wifi_off, size: 50),
            SizedBox(height: 10),
            Text("Offline mode - showing cached data"),
          ],
        );
      case ProductStatus.success:
        return ListView.builder(
          controller: _controller,
          itemCount: state.products.length + (state.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == state.products.length) {
              return const Padding(
                padding: EdgeInsets.all(8),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final product = state.products[index];
            return ListTile(
              title: Text(product.name),
              subtitle: Text("₹${product.price}"),
            );
          },
        );
      default:
        return SizedBox();

    }
  }
}
