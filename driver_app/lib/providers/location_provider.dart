import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../core/constants/app_constants.dart';
import 'driver_provider.dart';

class LocationState {
  final Position? currentPosition;
  final bool isTracking;
  final bool hasPermission;
  final String? error;

  const LocationState({
    this.currentPosition,
    this.isTracking = false,
    this.hasPermission = false,
    this.error,
  });

  LocationState copyWith({
    Position? currentPosition,
    bool? isTracking,
    bool? hasPermission,
    String? error,
  }) {
    return LocationState(
      currentPosition: currentPosition ?? this.currentPosition,
      isTracking: isTracking ?? this.isTracking,
      hasPermission: hasPermission ?? this.hasPermission,
      error: error,
    );
  }
}

class LocationNotifier extends StateNotifier<LocationState> {
  final Ref _ref;
  StreamSubscription<Position>? _positionSubscription;
  Timer? _locationTimer;

  LocationNotifier(this._ref) : super(const LocationState());

  @override
  void dispose() {
    stopTracking();
    super.dispose();
  }

  Future<bool> requestPermission() async {
    final permission = await Geolocator.requestPermission();
    final enabled = await Geolocator.isLocationServiceEnabled();

    final hasPermission = permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;

    state = state.copyWith(
      hasPermission: hasPermission && enabled,
      error: !enabled ? 'خدمة الموقع غير مفعلة' : null,
    );

    return state.hasPermission;
  }

  Future<Position?> getCurrentPosition() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      state = state.copyWith(currentPosition: position);
      return position;
    } catch (e) {
      state = state.copyWith(error: 'فشل الحصول على الموقع');
      return null;
    }
  }

  Future<void> startTracking() async {
    if (state.isTracking) return;

    final hasPermission = await requestPermission();
    if (!hasPermission) return;

    state = state.copyWith(isTracking: true);

    // Get initial position
    await getCurrentPosition();

    // Start periodic location updates (every 30 seconds)
    _locationTimer = Timer.periodic(
      const Duration(seconds: AppConstants.locationUpdateIntervalSeconds),
      (_) async {
        final position = await getCurrentPosition();
        if (position != null) {
          _ref.read(driverProvider.notifier).updateLocation(
                position.latitude,
                position.longitude,
              );
        }
      },
    );

    // Also subscribe to real-time updates
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 20,
      ),
    ).listen((position) {
      state = state.copyWith(currentPosition: position);
    });
  }

  void stopTracking() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _locationTimer?.cancel();
    _locationTimer = null;
    state = state.copyWith(isTracking: false);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final locationProvider = StateNotifierProvider<LocationNotifier, LocationState>((ref) {
  return LocationNotifier(ref);
});
