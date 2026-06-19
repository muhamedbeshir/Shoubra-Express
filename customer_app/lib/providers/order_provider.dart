import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_exception.dart';
import '../data/models/order_model.dart';
import '../data/repositories/order_repository.dart';

// ──────────────────────────────────────────────
// Order State
// ──────────────────────────────────────────────

class OrderState {
  final List<OrderModel> orders;
  final OrderModel? selectedOrder;
  final bool isLoading;
  final String? error;
  final bool isLoadingMore;
  final int currentPage;
  final bool hasReachedEnd;

  const OrderState({
    this.orders = const [],
    this.selectedOrder,
    this.isLoading = false,
    this.error,
    this.isLoadingMore = false,
    this.currentPage = 1,
    this.hasReachedEnd = false,
  });

  const OrderState.initial()
      : orders = const [],
        selectedOrder = null,
        isLoading = false,
        error = null,
        isLoadingMore = false,
        currentPage = 1,
        hasReachedEnd = false;

  OrderState copyWith({
    List<OrderModel>? orders,
    OrderModel? selectedOrder,
    bool? isLoading,
    String? error,
    bool? isLoadingMore,
    int? currentPage,
    bool? hasReachedEnd,
    bool clearSelectedOrder = false,
  }) {
    return OrderState(
      orders: orders ?? this.orders,
      selectedOrder:
          clearSelectedOrder ? null : (selectedOrder ?? this.selectedOrder),
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      currentPage: currentPage ?? this.currentPage,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
    );
  }

  @override
  String toString() =>
      'OrderState(orders: ${orders.length}, isLoading: $isLoading)';
}

// ──────────────────────────────────────────────
// Order Notifier
// ──────────────────────────────────────────────

class OrderNotifier extends StateNotifier<OrderState> {
  final OrderRepository _repository;

  OrderNotifier(this._repository) : super(const OrderState.initial());

  /// Fetch all orders for the current user.
  Future<void> getOrders({
    String? status,
    bool refresh = false,
  }) async {
    if (refresh) {
      state = state.copyWith(
        orders: const [],
        currentPage: 1,
        hasReachedEnd: false,
      );
    }
    state = state.copyWith(isLoading: true, error: null, currentPage: 1);
    try {
      final orders = await _repository.getOrders(status: status);
      state = state.copyWith(
        orders: orders,
        isLoading: false,
        hasReachedEnd: orders.isEmpty,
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

  /// Load more orders for pagination.
  Future<void> loadMoreOrders({String? status}) async {
    if (state.isLoadingMore || state.hasReachedEnd) return;

    state = state.copyWith(isLoadingMore: true);
    try {
      final nextPage = state.currentPage + 1;
      final orders = await _repository.getOrders(
        status: status,
        page: nextPage,
      );
      state = state.copyWith(
        orders: [...state.orders, ...orders],
        isLoadingMore: false,
        currentPage: nextPage,
        hasReachedEnd: orders.isEmpty,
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

  /// Fetch a single order by ID.
  Future<void> getOrder(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final order = await _repository.getOrder(id);
      state = state.copyWith(
        selectedOrder: order,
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

  /// Create a new order.
  Future<OrderModel?> createOrder({
    required int addressId,
    required String paymentMethod,
    String? couponCode,
    String? note,
    List<Map<String, dynamic>>? items,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final order = await _repository.createOrder(
        addressId: addressId,
        paymentMethod: paymentMethod,
        couponCode: couponCode,
        note: note,
        items: items,
      );
      // Prepend the new order to the list
      state = state.copyWith(
        orders: [order, ...state.orders],
        selectedOrder: order,
        isLoading: false,
        error: null,
      );
      return order;
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      return null;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return null;
    }
  }

  /// Update an order's status.
  Future<void> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final updatedOrder = await _repository.updateOrderStatus(
        orderId: orderId,
        status: status,
      );

      // Update the order in the list
      final updatedOrders = state.orders.map((order) {
        if (order.id == orderId) return updatedOrder;
        return order;
      }).toList();

      state = state.copyWith(
        orders: updatedOrders,
        selectedOrder:
            state.selectedOrder?.id == orderId ? updatedOrder : state.selectedOrder,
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

  /// Cancel an order.
  Future<void> cancelOrder(int orderId) async {
    await updateOrderStatus(orderId: orderId, status: 'cancelled');
  }

  /// Clear the selected order.
  void clearSelectedOrder() {
    state = state.copyWith(clearSelectedOrder: true);
  }

  /// Clear any error message.
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// ──────────────────────────────────────────────
// Provider
// ──────────────────────────────────────────────

final orderProvider =
    StateNotifierProvider<OrderNotifier, OrderState>((ref) {
  final repository = ref.read(orderRepositoryProvider);
  return OrderNotifier(repository);
});
