import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_exception.dart';
import '../data/models/address_model.dart';
import '../data/repositories/address_repository.dart';

// ──────────────────────────────────────────────
// Address State
// ──────────────────────────────────────────────

class AddressState {
  final List<AddressModel> addresses;
  final AddressModel? selectedAddress;
  final bool isLoading;
  final String? error;

  const AddressState({
    this.addresses = const [],
    this.selectedAddress,
    this.isLoading = false,
    this.error,
  });

  const AddressState.initial()
      : addresses = const [],
        selectedAddress = null,
        isLoading = false,
        error = null;

  AddressState copyWith({
    List<AddressModel>? addresses,
    AddressModel? selectedAddress,
    bool? isLoading,
    String? error,
    bool clearSelectedAddress = false,
  }) {
    return AddressState(
      addresses: addresses ?? this.addresses,
      selectedAddress: clearSelectedAddress
          ? null
          : (selectedAddress ?? this.selectedAddress),
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  /// Return the default address, if any.
  AddressModel? get defaultAddress {
    try {
      return addresses.firstWhere((a) => a.isDefault);
    } catch (_) {
      return addresses.isNotEmpty ? addresses.first : null;
    }
  }

  @override
  String toString() =>
      'AddressState(addresses: ${addresses.length}, isLoading: $isLoading)';
}

// ──────────────────────────────────────────────
// Address Notifier
// ──────────────────────────────────────────────

class AddressNotifier extends StateNotifier<AddressState> {
  final AddressRepository _repository;

  AddressNotifier(this._repository) : super(const AddressState.initial());

  /// Fetch all saved addresses.
  Future<void> getAddresses() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final addresses = await _repository.getAddresses();
      // Auto-select the default address
      final defaultAddr =
          addresses.isEmpty ? null : addresses.firstWhere(
            (a) => a.isDefault,
            orElse: () => addresses.first,
          );
      state = state.copyWith(
        addresses: addresses,
        selectedAddress: defaultAddr,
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

  /// Add a new address.
  Future<void> addAddress({
    required String label,
    required String fullAddress,
    required double latitude,
    required double longitude,
    String? building,
    String? floor,
    String? apartment,
    String? landmark,
    String? phone,
    bool isDefault = false,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final address = await _repository.addAddress(
        label: label,
        fullAddress: fullAddress,
        latitude: latitude,
        longitude: longitude,
        building: building,
        floor: floor,
        apartment: apartment,
        landmark: landmark,
        phone: phone,
        isDefault: isDefault,
      );

      List<AddressModel> updatedAddresses;
      if (isDefault) {
        // If the new address is default, unset others
        updatedAddresses = state.addresses
            .map((a) => a.copyWith(isDefault: false))
            .toList();
        updatedAddresses.add(address);
      } else {
        updatedAddresses = [...state.addresses, address];
      }

      state = state.copyWith(
        addresses: updatedAddresses,
        selectedAddress: isDefault ? address : state.selectedAddress,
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

  /// Update an existing address.
  Future<void> updateAddress({
    required int addressId,
    String? label,
    String? fullAddress,
    double? latitude,
    double? longitude,
    String? building,
    String? floor,
    String? apartment,
    String? landmark,
    String? phone,
    bool? isDefault,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final address = await _repository.updateAddress(
        addressId,
        label: label,
        fullAddress: fullAddress,
        latitude: latitude,
        longitude: longitude,
        building: building,
        floor: floor,
        apartment: apartment,
        landmark: landmark,
        phone: phone,
        isDefault: isDefault,
      );

      final updatedAddresses = state.addresses.map((a) {
        if (a.id == addressId) {
          if (isDefault == true) {
            // Unset default on all other addresses
            return address;
          }
          return address;
        }
        if (isDefault == true) {
          return a.copyWith(isDefault: false);
        }
        return a;
      }).toList();

      state = state.copyWith(
        addresses: updatedAddresses,
        selectedAddress:
            state.selectedAddress?.id == addressId ? address : state.selectedAddress,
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

  /// Delete an address.
  Future<void> deleteAddress(int addressId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.deleteAddress(addressId);
      final updatedAddresses =
          state.addresses.where((a) => a.id != addressId).toList();

      AddressModel? newSelected;
      if (state.selectedAddress?.id == addressId) {
        newSelected = updatedAddresses.isEmpty
            ? null
            : updatedAddresses.firstWhere(
                (a) => a.isDefault,
                orElse: () => updatedAddresses.first,
              );
      }

      state = state.copyWith(
        addresses: updatedAddresses,
        selectedAddress: newSelected,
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

  /// Set an address as the default.
  Future<void> setDefault(int addressId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final address = await _repository.setDefault(addressId);
      final updatedAddresses = state.addresses.map((a) {
        if (a.id == addressId) return address;
        return a.copyWith(isDefault: false);
      }).toList();

      state = state.copyWith(
        addresses: updatedAddresses,
        selectedAddress: address,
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

  /// Select an address (without API call).
  void selectAddress(AddressModel address) {
    state = state.copyWith(selectedAddress: address);
  }

  /// Clear the selected address.
  void clearSelectedAddress() {
    state = state.copyWith(clearSelectedAddress: true);
  }

  /// Clear any error message.
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// ──────────────────────────────────────────────
// Provider
// ──────────────────────────────────────────────

final addressProvider =
    StateNotifierProvider<AddressNotifier, AddressState>((ref) {
  final repository = ref.read(addressRepositoryProvider);
  return AddressNotifier(repository);
});
