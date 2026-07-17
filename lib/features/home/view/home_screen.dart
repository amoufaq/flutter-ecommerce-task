import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/app_router.dart';
import '../../../core/widgets/async_error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../data/models/product.dart';
import '../../cart/viewmodel/cart_cubit.dart';
import '../../cart/viewmodel/cart_state.dart';
import '../viewmodel/home_cubit.dart';
import '../viewmodel/home_state.dart';
import 'product_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.profile);
            },
            icon: const Icon(Icons.person),
          ),
          BlocBuilder<CartCubit, CartState>(
            builder: (context, state) {
              final count = state.lines.fold<int>(
                0,
                (s, line) => s + line.quantity,
              );
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton(
                  tooltip: 'Cart',
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.cart);
                  },
                  icon: Badge(
                    isLabelVisible: count > 0,
                    label: Text('$count'),
                    child: const Icon(Icons.shopping_cart_outlined),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          return switch (state) {
            HomeInitial() => const LoadingView(),
            HomeLoading() => const LoadingView(message: 'Loading products…'),
            HomeError(:final message) => AsyncErrorView(
                message: message,
                onRetry: () => context.read<HomeCubit>().retry(),
              ),
            HomeLoaded(
              :final categories,
              :final selectedCategory,
              :final searchQuery,
            ) =>
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HomeFiltersBar(
                    categories: categories,
                    selectedCategory: selectedCategory,
                    searchQuery: searchQuery,
                    onSearchChanged: (value) =>
                        context.read<HomeCubit>().setSearchQuery(value),
                    onSearchClear: () =>
                        context.read<HomeCubit>().setSearchQuery(''),
                    onCategorySelected: (category) =>
                        context.read<HomeCubit>().selectCategory(category),
                  ),
                  Expanded(
                    child: BlocBuilder<HomeCubit, HomeState>(
                      buildWhen: (previous, current) {
                        if (previous is HomeLoaded && current is HomeLoaded) {
                          return previous.visibleProducts !=
                                  current.visibleProducts ||
                              previous.searchQuery != current.searchQuery;
                        }
                        return previous != current;
                      },
                      builder: (context, state) {
                        final loaded = state as HomeLoaded;
                        return _ProductGrid(
                          products: loaded.visibleProducts,
                          isSearching: loaded.searchQuery.trim().isNotEmpty,
                        );
                      },
                    ),
                  ),
                ],
              ),
          };
        },
      ),
    );
  }
}

class _HomeFiltersBar extends StatelessWidget {
  const _HomeFiltersBar({
    required this.categories,
    required this.selectedCategory,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onSearchClear,
    required this.onCategorySelected,
  });

  final List<String> categories;
  final String? selectedCategory;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchClear;
  final ValueChanged<String?> onCategorySelected;

  static const double _maxContentWidth = 1200;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ProductSearchField(
                searchQuery: searchQuery,
                onChanged: onSearchChanged,
                onClear: onSearchClear,
              ),
              const SizedBox(height: 12),
              Text(
                'Categories',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  children: [
                    _CategoryChip(
                      label: 'All',
                      selected: selectedCategory == null,
                      onSelected: () => onCategorySelected(null),
                    ),
                    ...categories.map(
                      (category) => _CategoryChip(
                        label: category,
                        selected: selectedCategory == category,
                        onSelected: () => onCategorySelected(category),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
        showCheckmark: false,
      ),
    );
  }
}

class _ProductSearchField extends StatefulWidget {
  const _ProductSearchField({
    required this.searchQuery,
    required this.onChanged,
    required this.onClear,
  });

  final String searchQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  State<_ProductSearchField> createState() => _ProductSearchFieldState();
}

class _ProductSearchFieldState extends State<_ProductSearchField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.searchQuery);
  }

  @override
  void didUpdateWidget(covariant _ProductSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != _controller.text) {
      _controller.text = widget.searchQuery;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SearchBar(
      controller: _controller,
      hintText: 'Search products…',
      leading: Icon(Icons.search, color: theme.colorScheme.onSurfaceVariant),
      trailing: widget.searchQuery.trim().isEmpty
          ? null
          : [
              IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _controller.clear();
                  widget.onClear();
                },
                icon: const Icon(Icons.close),
              ),
            ],
      onChanged: widget.onChanged,
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStatePropertyAll(
        theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 12),
      ),
    );
  }
}

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({
    required this.products,
    this.isSearching = false,
  });

  final List<Product> products;
  final bool isSearching;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSearching ? Icons.search_off : Icons.inventory_2_outlined,
                size: 64,
                color: theme.colorScheme.outline,
              ),
              const SizedBox(height: 16),
              Text(
                isSearching
                    ? 'No products match your search.'
                    : 'No products in this category.',
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 900
            ? 4
            : width >= 600
                ? 3
                : 2;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return ProductCard(
                  product: product,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.productDetail,
                      arguments: product,
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }
}
