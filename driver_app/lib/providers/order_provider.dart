import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_constants.dart';
import '../data/models/order_model.dart';
import '../data/repositories/order_repository.dart';
import 'auth_provider.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(ref.watch(apiClientProvider));
});

class OrderState {
  final List<OrderModel> incomingOrders;
  final OrderModel? currentOrder;
  final bool isLoading;
  final String? error;
  final bool isPolling;

  const OrderState({
    this.incomingOrders = const [],
    this.currentOrder,
    this.isLoading = false,
    this.error,
    this.isPolling = false,
  });

  OrderState copyWith({
    List<OrderModel>? incomingOrders,
    OrderModel? currentOrder,
    bool? isLoading,
    String? error,
    bool? isPolling,
  }) {
    return OrderState(
      incomingOrders: incomingOrders ?? this.incomingOrders,
      currentOrder: currentOrder ?? this.currentOrder,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isPolling: isPolling ?? this.isPolling,
    );
  }
}

class OrderNotifier extends StateNotifier<OrderState> {
  final OrderRepository _orderRepository;
  Timer? _pollTimer;

  OrderNotifier(this._orderRepository) : super(const OrderState());

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }

  Future<void> loadIncomingOrders() async {
    state = state.copyWith(isLoading: true);
    try {
      final orders = await _orderRepository.getIncomingOrders();
      state = state.copyWith(
        incomingOrders: orders,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadOrderDetails(int orderId) async {
    state = state.copyWith(isLoading: true);
    try {
      final order = await _orderRepository.getOrderDetails(orderId);
      state = state.copyWith(currentOrder: order, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> acceptOrder(int orderId) async {
    try {
      final order = await _orderRepository.acceptOrder(orderId);
      state = state.copyWith(
        currentOrder: order,
        incomingOrders: state.incomingOrders.where((o) => o.id != orderId).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> declineOrder(int orderId) async {
    state = state.copyWith(
      incomingOrders: state.incomingOrders.where((o) => o.id != orderId).toList(),
    );
  }

  Future<void> pickupOrder(int orderId) async {
    try {
      final order = await _orderRepository.pickupOrder(orderId);
      state = state.copyWith(currentOrder: order);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> startDelivery(int orderId) async {
    try {
      final order = await _orderRepository.startDelivery(orderId);
      state = state.copyWith(currentOrder: order);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> confirmDelivery(int orderId) async {
    try {
      final order = await _orderRepository.confirmDelivery(orderId);
      state = state.copyWith(currentOrder: order);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void startPolling() {
    if (state.isPolling) return;
    state = state.copyWith(isPolling: true);
    _pollTimer = Timer.periodic(
      const Duration(seconds: AppConstants.orderPollIntervalSeconds),
      (_) => loadIncomingOrders(),
    );
  }

  void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
    state = state.copyWith(isPolling: false);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final orderProvider = StateNotifierProvider<OrderNotifier, OrderState>((ref) {
  return OrderNotifier(ref.watch(orderRepositoryProvider));
});
