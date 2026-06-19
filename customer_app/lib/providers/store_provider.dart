import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_exception.dart';
import '../data/models/store_model.dart';
import '../data/repositories/store_repository.dart';

// ──────────────────────────────────────────────
// Store State
// ──────────────────────────────────────────────

class StoreState {
  final List<StoreModel> stores;
  final StoreModel? selectedStore;
  final bool isLoading;
  final String? error;
  final bool isLoadingMore;
  final int currentPage;
  final bool hasReachedEnd;

  const StoreState({
    this.stores = const [],
    this.selectedStore,
    this.isLoading = false,
    this.error,
    this.isLoadingMore = false,
    this.currentPage = 1,
    this.hasReachedEnd = false,
  });

  const StoreState.initial()
      : stores = const [],
        selectedStore = null,
        isLoading = false,
        error = null,
        isLoadingMore = false,
        currentPage = 1,
        hasReachedEnd = false;

  StoreState copyWith({
    List<StoreModel>? stores,
    StoreModel? selectedStore,
    bool? isLoading,
    String? error,
    bool? isLoadingMore,
    int? currentPage,
    bool? hasReachedEnd,
    bool clearSelectedStore = false,
  }) {
    return StoreState(
      stores: stores ?? this.stores,
      selectedStore: clearSelectedStore ? null : (selectedStore ?? this.selectedStore),
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      currentPage: currentPage ?? this.currentPage,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
    );
  }

  @override
  String toString() =>
      'StoreState(stores: ${stores.length}, isLoading: $isLoading)';
}

// ──────────────────────────────────────────────
// Store Notifier
// ──────────────────────────────────────────────

class StoreNotifier extends StateNotifier<StoreState> {
  final StoreRepository _repository;

  StoreNotifier(this._repository) : super(const StoreState.initial());

  /// Fetch stores, optionally filtered by category or location.
  Future<void> getStores({
    String? category,
    double? latitude,
    double? longitude,
    bool refresh = false,
  }) async {
    if (refresh) {
      state = state.copyWith(
        stores: const [],
        currentPage: 1,
        hasReachedEnd: false,
      );
    }
    state = state.copyWith(isLoading: true, error: null, currentPage: 1);
    try {
      final stores = await _repository.getStores(
        category: category,
        latitude: latitude,
        longitude: longitude,
      );
      state = state.copyWith(
        stores: stores,
        isLoading: false,
        hasReachedEnd: stores.isEmpty,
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

  /// Load more stores for pagination.
  Future<void> loadMoreStores({
    String? category,
    double? latitude,
    double? longitude,
  }) async {
    if (state.isLoadingMore || state.hasReachedEnd) return;

    state = state.copyWith(isLoadingMore: true);
    try {
      final nextPage = state.currentPage + 1;
      final stores = await _repository.getStores(
        category: category,
        latitude: latitude,
        longitude: longitude,
        page: nextPage,
      );
      state = state.copyWith(
        stores: [...state.stores, ...stores],
        isLoadingMore: false,
        currentPage: nextPage,
        hasReachedEnd: stores.isEmpty,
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

  /// Fetch a single store by ID.
  Future<void> getStore(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final store = await _repository.getStore(id);
      state = state.copyWith(
        selectedStore: store,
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

  /// Search stores by name or description.
  Future<void> searchStores(String query) async {
    if (query.trim().isEmpty) {
      await getStores();
      return;
    }
    state = state.copyWith(isLoading: true, error: null);
    try {
      final stores = await _repository.searchStores(query.trim());
      state = state.copyWith(
        stores: stores,
        isLoading: false,
        hasReachedEnd: true,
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

  /// Clear the selected store.
  void clearSelectedStore() {
    state = state.copyWith(clearSelectedStore: true);
  }

  /// Clear any error message.
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// ──────────────────────────────────────────────
// Provider
// ──────────────────────────────────────────────

final storeProvider = StateNotifierProvider<StoreNotifier, StoreState>((ref) {
  final repository = ref.read(storeRepositoryProvider);
  return StoreNotifier(repository);
});
