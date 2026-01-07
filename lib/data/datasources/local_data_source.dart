import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';

abstract class LocalDataSource {
  Future<void> cacheProducts(List<ProductModel> products);
  Future<List<ProductModel>> getCachedProducts();
}

class LocalDataSourceImpl implements LocalDataSource {
  static const cachedKey = "CACHED_PRODUCTS";

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = products.map((e) => e.toJson()).toList();
    prefs.setString(cachedKey, json.encode(jsonList));
  }

  @override
  Future<List<ProductModel>> getCachedProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(cachedKey);

    if (jsonString == null) return [];

    final List decoded = json.decode(jsonString);
    return decoded.map((e) => ProductModel.fromJson(e)).toList();
  }
}
