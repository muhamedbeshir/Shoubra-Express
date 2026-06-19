import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_exception.dart';
import '../data/models/product_model.dart';
import '../data/models/category_model.dart';
import '../data/repositories/product_repository.dart';

// ──────────────────────────────────────────────
// Product State
// ──────────────────────────────────────────────

class ProductState {
  final List<ProductModel> products;
  final List<CategoryModel> categories;
  final ProductModel? selectedProduct;
  final bool isLoading;
  final String? error;
  final List<ProductModel> searchResults;
  final bool isSearching;
  final bool isLoadingMore;
  final int currentPage;
  final bool hasReachedEnd;

  const ProductState({
    this.products = const [],
    this.categories = const [],
    this.selectedProduct,
    this.isLoading = false,
    this.error,
    this.searchResults = const [],
    this.isSearching = false,
    this.isLoadingMore = false,
    this.currentPage = 1,
    this.hasReachedEnd = false,
  });

  const ProductState.initial()
      : products = const [],
        categories = const [],
        selectedProduct = null,
        isLoading = false,
        error = null,
        searchResults = const [],
        isSearching = false,
        isLoadingMore = false,
        currentPage = 1,
        hasReachedEnd = false;

  ProductState copyWith({
    List<ProductModel>? products,
    List<CategoryModel>? categories,
    ProductModel? selectedProduct,
    bool? isLoading,
    String? error,
    List<ProductModel>? searchResults,
    bool? isSearching,
    bool? isLoadingMore,
    int? currentPage,
    bool? hasReachedEnd,
    bool clearSelectedProduct = false,
  }) {
    return ProductState(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      selectedProduct: clearSelectedProduct
          ? null
          : (selectedProduct ?? this.selectedProduct),
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchResults: searchResults ?? this.searchResults,
      isSearching: isSearching ?? this.isSearching,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      currentPage: currentPage ?? this.currentPage,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
    );
  }

  @override
  String toString() =>
      'ProductState(products: ${products.length}, categories: ${categories.length}, isLoading: $isLoading)';
}

// ──────────────────────────────────────────────
// Product Notifier
// ──────────────────────────────────────────────

class ProductNotifier extends StateNotifier<ProductState> {
  final ProductRepository _repository;

  ProductNotifier(this._repository) : super(const ProductState.initial());

  /// Fetch products, optionally filtered by store or category.
  Future<void> getProducts({
    int? storeId,
    int? categoryId,
    bool refresh = false,
  }) async {
    if (refresh) {
      state = state.copyWith(
        products: const [],
        currentPage: 1,
        hasReachedEnd: false,
      );
    }
    state = state.copyWith(isLoading: true, error: null, currentPage: 1);
    try {
      final products = await _repository.getProducts(
        storeId: storeId,
        categoryId: categoryId,
      );
      state = state.copyWith(
        products: products,
        isLoading: false,
        hasReachedEnd: products.isEmpty,
        error: null,
      );
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Load more products for pagination.
  Future<void> loadMoreProducts({
    int? storeId,
    int? categoryId,
  }) async {
    if (state.isLoadingMore || state.hasReachedEnd) return;

    state = state.copyWith(isLoadingMore: true);
    try {
      final nextPage = state.currentPage + 1;
      final products = await _repository.getProducts(
        storeId: storeId,
        categoryId: categoryId,
        page: nextPage,
      );
      state = state.copyWith(
        products: [...state.products, ...products],
        isLoadingMore: false,
        currentPage: nextPage,
        hasReachedEnd: products.isEmpty,
      );
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoadingMore: false,
        error: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingMore: false,
        error: e.toString(),
      );
    }
  }

  /// Fetch a single product by ID.
  Future<void> getProduct(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final product = await _repository.getProduct(id);
      state = state.copyWith(
        selectedProduct: product,
        isLoading: false,
        error: null,
      );
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Fetch all product categories.
  Future<void> getCategories() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final categories = await _repository.getCategories();
      state = state.copyWith(
        categories: categories,
        isLoading: false,
        error: null,
      );
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Search products by query.
  Future<void> searchProducts(String query) async {
    if (query.trim().isEmpty) {
      state = state.copyWith(
        searchResults: const [],
        isSearching: false,
      );
      return;
    }
    state = state.copyWith(isSearching: true, error: null);
    try {
      final results = await _repository.searchProducts(query.trim());
      state = state.copyWith(
        searchResults: results,
        isSearching: false,
        error: null,
      );
    } on ApiException catch (e) {
      state = state.copyWith(
        isSearching: false,
        error: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isSearching: false,
        error: e.toString(),
      );
    }
  }

  /// Clear search results.
  void clearSearch() {
    state = state.copyWith(
      searchResults: const [],
      isSearching: false,
    );
  }

  /// Clear the selected product.
  void clearSelectedProduct() {
    state = state.copyWith(clearSelectedProduct: true);
  }

  /// Clear any error message.
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// ──────────────────────────────────────────────
// Provider
// ──────────────────────────────────────────────

final productProvider =
    StateNotifierProvider<ProductNotifier, ProductState>((ref) {
  final repository = ref.read(productRepositoryProvider);
  return ProductNotifier(repository);
});
