import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_exception.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';

// ──────────────────────────────────────────────
// Auth State
// ──────────────────────────────────────────────

class AuthState {
  final UserModel? user;
  final bool isAuthenticated;
  final bool isLoading;
  final String? error;
  final bool isLoggingOut;

  const AuthState({
    this.user,
    this.isAuthenticated = false,
    this.isLoading = false,
    this.error,
    this.isLoggingOut = false,
  });

  const AuthState.initial()
      : user = null,
        isAuthenticated = false,
        isLoading = false,
        error = null,
        isLoggingOut = false;

  AuthState copyWith({
    UserModel? user,
    bool? isAuthenticated,
    bool? isLoading,
    String? error,
    bool? isLoggingOut,
  }) {
    return AuthState(
      user: user ?? this.user,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isLoggingOut: isLoggingOut ?? this.isLoggingOut,
    );
  }

  @override
  String toString() =>
      'AuthState(isAuthenticated: $isAuthenticated, isLoading: $isLoading, user: ${user?.fullName})';
}

// ──────────────────────────────────────────────
// Auth Notifier
// ──────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AuthState.initial());

  /// Login with phone and password.
  /// The repository stores the token on success.
  Future<void> login({
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _repository.login(
        phone: phone,
        password: password,
      );
      state = state.copyWith(
        user: user,
        isAuthenticated: true,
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

  /// Register a new user account.
  /// The repository stores the token on success.
  Future<void> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    String? avatar,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _repository.register(
        fullName: fullName,
        phone: phone,
        email: email,
        password: password,
        avatar: avatar,
      );
      state = state.copyWith(
        user: user,
        isAuthenticated: true,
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

  /// Logout the current user.
  Future<void> logout() async {
    state = state.copyWith(isLoggingOut: true, error: null);
    try {
      await _repository.logout();
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoggingOut: false,
        error: e.message,
      );
      return;
    } catch (e) {
      state = state.copyWith(
        isLoggingOut: false,
        error: e.toString(),
      );
      return;
    }
    state = const AuthState.initial();
  }

  /// Fetch the authenticated user's profile.
  Future<void> getProfile() async {
    if (!state.isAuthenticated) return;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _repository.getProfile();
      state = state.copyWith(
        user: user,
        isAuthenticated: true,
        isLoading: false,
        error: null,
      );
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        state = const AuthState.initial();
      } else {
        state = state.copyWith(
          isLoading: false,
          error: e.message,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Update the user's profile.
  Future<void> updateProfile({
    String? fullName,
    String? phone,
    String? email,
    String? avatar,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _repository.updateProfile(
        fullName: fullName,
        phone: phone,
        email: email,
        avatar: avatar,
      );
      state = state.copyWith(
        user: user,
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

  /// Change the user's password.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      state = state.copyWith(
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

  /// Clear any error message.
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// ──────────────────────────────────────────────
// Provider
// ──────────────────────────────────────────────

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.read(authRepositoryProvider);
  return AuthNotifier(repository);
});
