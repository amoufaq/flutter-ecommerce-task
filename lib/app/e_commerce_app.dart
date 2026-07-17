import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repositories/auth_repository.dart';
import '../data/repositories/cart_repository.dart';
import '../data/repositories/product_repository.dart';
import '../features/auth/viewmodel/auth_cubit.dart';
import '../features/auth/viewmodel/auth_state.dart';
import '../features/cart/viewmodel/cart_cubit.dart';
import 'app_router.dart';
import 'app_theme.dart';

class ECommerceApp extends StatelessWidget {
  const ECommerceApp({
    super.key,
    required this.productRepository,
    required this.cartRepository,
    required this.authRepository,
  });

  final ProductRepository productRepository;
  final CartRepository cartRepository;
  final AuthRepository authRepository;

  @override
  Widget build(BuildContext context) {
    final router = AppRouter(productRepository);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ProductRepository>.value(value: productRepository),
        RepositoryProvider<CartRepository>.value(value: cartRepository),
        RepositoryProvider<AuthRepository>.value(value: authRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => CartCubit(cartRepository)),
          BlocProvider(
            create: (_) => AuthCubit(authRepository)..checkSession(),
          ),
        ],
        child: BlocBuilder<AuthCubit, AuthState>(
          buildWhen: (previous, current) {
            if (previous is AuthInitial) return true;
            final wasLoggedIn = previous is AuthAuthenticated;
            final isLoggedIn = current is AuthAuthenticated;
            return wasLoggedIn != isLoggedIn;
          },
          builder: (context, state) {
            if (state is AuthInitial) {
              return MaterialApp(
                title: 'Shop',
                theme: buildAppTheme(),
                home: const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                ),
              );
            }

            final loggedIn = state is AuthAuthenticated;
            return MaterialApp(
              key: ValueKey(loggedIn),
              title: 'Shop',
              theme: buildAppTheme(),
              initialRoute: loggedIn ? AppRoutes.home : AppRoutes.signIn,
              onGenerateRoute: router.onGenerateRoute,
            );
          },
        ),
      ),
    );
  }
}
