import '../models/product.dart';
import '../datasources/remote/fake_store_api_client.dart';

class ProductRepository {
  ProductRepository(this._client);

  final FakeStoreApiClient _client;

  Future<List<Product>> fetchProducts() async {
    final raw = await _client.getProducts();
    return raw.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<String>> fetchCategories() async {
    final raw = await _client.getCategories();
    return raw.map((e) => e as String).toList();
  }

  Future<List<Product>> fetchProductsByCategory(String category) async {
    final raw = await _client.getProductsByCategory(category);
    return raw.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Product> fetchProductById(int id) async {
    final map = await _client.getProduct(id);
    return Product.fromJson(map);
  }
}
