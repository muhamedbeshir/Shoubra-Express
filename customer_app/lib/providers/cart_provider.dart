import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_exception.dart';
import '../data/models/cart_model.dart';
import '../data/models/cart_item_model.dart';
import '../data/repositories/cart_repository.dart';

// ──────────────────────────────────────────────
// Cart State
// ──────────────────────────────────────────────

class CartState {
  final List<CartItemModel> items;
  final double subtotal;
  final double deliveryFee;
  final double discount;
  final double total;
  final int itemCount;
  final bool isLoading;
  final String? error;
  final String? appliedCoupon;

  const CartState({
    this.items = const [],
    this.subtotal = 0.0,
    this.deliveryFee = 0.0,
    this.discount = 0.0,
    this.total = 0.0,
    this.itemCount = 0,
    this.isLoading = false,
    this.error,
    this.appliedCoupon,
  });

  const CartState.initial()
      : items = const [],
        subtotal = 0.0,
        deliveryFee = 0.0,
        discount = 0.0,
        total = 0.0,
        itemCount = 0,
        isLoading = false,
        error = null,
        appliedCoupon = null;

  CartState copyWith({
    List<CartItemModel>? items,
    double? subtotal,
    double? deliveryFee,
    double? discount,
    double? total,
    int? itemCount,
    bool? isLoading,
    String? error,
    String? appliedCoupon,
    bool clearCoupon = false,
  }) {
    return CartState(
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      discount: discount ?? this.discount,
      total: total ?? this.total,
      itemCount: itemCount ?? this.itemCount,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      appliedCoupon: clearCoupon ? null : (appliedCoupon ?? this.appliedCoupon),
    );
  }

  CartState _recalculate() {
    final subtotal = items.fold<double>(0.0, (sum, item) => sum + item.totalPrice);
    final itemCount = items.fold<int>(0, (count, item) => count + item.quantity);
    final total = subtotal + deliveryFee - discount;
    return copyWith(
      subtotal: subtotal,
      total: total > 0 ? total : 0.0,
      itemCount: itemCount,
    );
  }

  @override
  String toString() =>
      'CartState(items: ${items.length}, subtotal: $subtotal, total: $total)';
}

// ──────────────────────────────────────────────
// Cart Notifier
// ──────────────────────────────────────────────

class CartNotifier extends StateNotifier<CartState> {
  final CartRepository _repository;

  CartNotifier(this._repository) : super(const CartState.initial());

  /// Fetch the current user's cart from the API.
  Future<void> getCart() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final cartItems = await _repository.getCart();
      state = CartState(
        items: cartItems,
      )._recalculate();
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

  /// Add a product to the cart.
  Future<void> addToCart({
    required int productId,
    required int quantity,
    int? storeId,
    List<Map<String, dynamic>>? addons,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.addToCart(
        productId: productId,
        quantity: quantity,
        storeId: storeId,
        addons: addons,
      );
      // Refresh cart after adding
      await getCart();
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

  /// Update the quantity of a cart item.
  Future<void> updateQuantity({
    required int cartItemId,
    required int quantity,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      if (quantity <= 0) {
        await _repository.removeItem(cartItemId);
      } else {
        await _repository.updateQuantity(
          cartItemId: cartItemId,
          quantity: quantity,
        );
      }
      // Optimistic local update for responsiveness
      final updatedItems = state.items.where((item) {
        if (item.id == cartItemId) {
          return quantity > 0;
        }
        return true;
      }).map((item) {
        if (item.id == cartItemId && quantity > 0) {
          return item.copyWith(quantity: quantity);
        }
        return item;
      }).toList();

      state = CartState(
        items: updatedItems,
        deliveryFee: state.deliveryFee,
        discount: state.discount,
        appliedCoupon: state.appliedCoupon,
      )._recalculate();

      // Refresh from API to ensure consistency
      await getCart();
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

  /// Remove an item from the cart.
  Future<void> removeItem(int cartItemId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.removeItem(cartItemId);
      // Optimistic local removal
      final updatedItems = state.items.where((item) => item.id != cartItemId).toList();
      state = CartState(
        items: updatedItems,
        deliveryFee: state.deliveryFee,
        discount: state.discount,
        appliedCoupon: state.appliedCoupon,
      )._recalculate();
      // Refresh from API
      await getCart();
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

  /// Clear the entire cart.
  Future<void> clearCart() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.clearCart();
      state = const CartState.initial();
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

  /// Apply a coupon code.
  Future<void> applyCoupon(String code) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _repository.applyCoupon(code);
      final discount = (result['discount'] as num?)?.toDouble() ?? 0.0;
      state = state.copyWith(
        discount: discount,
        appliedCoupon: code,
        isLoading: false,
        error: null,
      );
      state = state._recalculate();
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

  /// Remove the applied coupon.
  void removeCoupon() {
    state = state.copyWith(
      discount: 0.0,
      clearCoupon: true,
    );
    state = state._recalculate();
  }

  /// Set the delivery fee.
  void setDeliveryFee(double fee) {
    state = state.copyWith(deliveryFee: fee);
    state = state._recalculate();
  }

  /// Clear any error message.
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// ──────────────────────────────────────────────
// Provider
// ──────────────────────────────────────────────

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  final repository = ref.read(cartRepositoryProvider);
  return CartNotifier(repository);
});
