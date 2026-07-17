import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/product.dart';
import '../data/repositories/product_repository.dart';
import '../features/auth/view/sign_in_screen.dart';
import '../features/auth/view/sign_up_screen.dart';
import '../features/cart/view/cart_screen.dart';
import '../features/home/view/home_screen.dart';
import '../features/home/viewmodel/home_cubit.dart';
import '../features/product_detail/view/product_detail_screen.dart';
import '../features/profile/view/profile_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String productDetail = '/product';
  static const String cart = '/cart';
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String profile = '/profile';
}

class AppRouter {
  AppRouter(this._productRepository);

  final ProductRepository _productRepository;

  Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (context) => BlocProvider(
            create: (_) => HomeCubit(_productRepository)..load(),
            child: const HomeScreen(),
          ),
        );
      case AppRoutes.productDetail:
        final product = settings.arguments as Product?;
        if (product == null) {
          return MaterialPageRoute<void>(
            builder: (_) => const _MissingArgsScreen(),
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ProductDetailScreen(product: product),
        );
      case AppRoutes.cart:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const CartScreen(),
        );
      case AppRoutes.signIn:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SignInScreen(),
        );
      case AppRoutes.signUp:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SignUpScreen(),
        );
      case AppRoutes.profile:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ProfileScreen(),
        );
      default:
        return null;
    }
  }
}

class _MissingArgsScreen extends StatelessWidget {
  const _MissingArgsScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: const Center(child: Text('Missing product')),
    );
  }
}
