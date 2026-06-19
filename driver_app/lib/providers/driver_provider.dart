import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/driver_model.dart';
import '../data/models/earning_model.dart';
import '../data/repositories/driver_repository.dart';
import '../data/repositories/payment_repository.dart';
import 'auth_provider.dart';

final driverRepositoryProvider = Provider<DriverRepository>((ref) {
  return DriverRepository(ref.watch(apiClientProvider));
});

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository(ref.watch(apiClientProvider));
});

class DriverState {
  final DriverModel? driver;
  final bool isOnline;
  final bool isToggling;
  final EarningModel? todayEarnings;
  final Map<String, double> performanceStats;
  final bool isLoading;
  final String? error;

  const DriverState({
    this.driver,
    this.isOnline = false,
    this.isToggling = false,
    this.todayEarnings,
    this.performanceStats = const {},
    this.isLoading = false,
    this.error,
  });

  DriverState copyWith({
    DriverModel? driver,
    bool? isOnline,
    bool? isToggling,
    EarningModel? todayEarnings,
    Map<String, double>? performanceStats,
    bool? isLoading,
    String? error,
  }) {
    return DriverState(
      driver: driver ?? this.driver,
      isOnline: isOnline ?? this.isOnline,
      isToggling: isToggling ?? this.isToggling,
      todayEarnings: todayEarnings ?? this.todayEarnings,
      performanceStats: performanceStats ?? this.performanceStats,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class DriverNotifier extends StateNotifier<DriverState> {
  final DriverRepository _driverRepository;
  final PaymentRepository _paymentRepository;

  DriverNotifier(this._driverRepository, this._paymentRepository)
      : super(const DriverState());

  Future<void> loadDriverProfile() async {
    state = state.copyWith(isLoading: true);
    try {
      final driver = await _driverRepository.getProfile();
      state = state.copyWith(
        driver: driver,
        isOnline: driver.isOnline,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> toggleOnline() async {
    state = state.copyWith(isToggling: true);
    try {
      if (state.isOnline) {
        await _driverRepository.goOffline();
        state = state.copyWith(isOnline: false, isToggling: false);
      } else {
        await _driverRepository.goOnline();
        state = state.copyWith(isOnline: true, isToggling: false);
      }
    } catch (e) {
      state = state.copyWith(isToggling: false, error: e.toString());
    }
  }

  Future<void> updateLocation(double lat, double lng) async {
    try {
      await _driverRepository.updateLocation(lat, lng);
    } catch (_) {}
  }

  Future<void> loadTodayEarnings() async {
    try {
      final earnings = await _paymentRepository.getEarnings(period: 'today');
      state = state.copyWith(todayEarnings: earnings);
    } catch (_) {}
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final driverProvider = StateNotifierProvider<DriverNotifier, DriverState>((ref) {
  return DriverNotifier(
    ref.watch(driverRepositoryProvider),
    ref.watch(paymentRepositoryProvider),
  );
});
