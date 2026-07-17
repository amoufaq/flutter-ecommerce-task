import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../../../data/repositories/product_repository.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(const HomeInitial());

  final ProductRepository _repository;

  Future<void> load() async {
    emit(const HomeLoading());
    try {
      final categories = await _repository.fetchCategories();
      final products = await _repository.fetchProducts();
      emit(HomeLoaded(
        products: products,
        categories: categories,
        selectedCategory: null,
        searchQuery: '',
      ));
    } on AppException catch (e) {
      emit(HomeError(e.message));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  void setSearchQuery(String query) {
    final current = state;
    if (current is! HomeLoaded) return;
    emit(current.copyWith(searchQuery: query));
  }

  Future<void> selectCategory(String? category) async {
    final current = state;
    if (current is! HomeLoaded) return;

    final searchQuery = current.searchQuery;

    if (category == null || category.isEmpty) {
      emit(const HomeLoading());
      try {
        final products = await _repository.fetchProducts();
        emit(HomeLoaded(
          products: products,
          categories: current.categories,
          selectedCategory: null,
          searchQuery: searchQuery,
        ));
      } on AppException catch (e) {
        emit(HomeError(e.message));
      } catch (e) {
        emit(HomeError(e.toString()));
      }
      return;
    }

    emit(const HomeLoading());
    try {
      final products = await _repository.fetchProductsByCategory(category);
      emit(HomeLoaded(
        products: products,
        categories: current.categories,
        selectedCategory: category,
        searchQuery: searchQuery,
      ));
    } on AppException catch (e) {
      emit(HomeError(e.message));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  Future<void> retry() => load();
}
