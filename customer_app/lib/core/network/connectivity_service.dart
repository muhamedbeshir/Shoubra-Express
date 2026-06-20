import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Service to monitor network connectivity status.
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  final ValueNotifier<bool> isConnected = ValueNotifier<bool>(true);
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  /// Initialize and start listening for connectivity changes.
  void initialize() {
    _connectivity.checkConnectivity().then((result) {
      isConnected.value = !result.contains(ConnectivityResult.none);
    });
    _subscription = _connectivity.onConnectivityChanged.listen((result) {
      isConnected.value = !result.contains(ConnectivityResult.none);
      if (kDebugMode) {
        debugPrint('Connectivity changed: ${isConnected.value}');
      }
    });
  }

  /// Check current connectivity status immediately.
  Future<bool> checkConnectivity() async {
    final result = await _connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  /// Dispose subscription.
  void dispose() {
    _subscription?.cancel();
  }
}
