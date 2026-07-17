import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/e_commerce_app.dart';
import 'data/datasources/local/auth_local_data_source.dart';
import 'data/datasources/local/cart_local_data_source.dart';
import 'data/datasources/remote/fake_store_api_client.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/cart_repository.dart';
import 'data/repositories/product_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final apiClient = FakeStoreApiClient();

  final cartRepository = CartRepository(CartLocalDataSource(prefs));
  final productRepository = ProductRepository(apiClient);
  final authRepository = AuthRepository(
    apiClient,
    AuthLocalDataSource(prefs),
  );

  runApp(
    ECommerceApp(
      productRepository: productRepository,
      cartRepository: cartRepository,
      authRepository: authRepository,
    ),
  );
}
