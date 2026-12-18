import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

// Auth State class
class AuthState {
  final UserModel? user;
  final bool isLoading;
  final bool isInitializing;
  final String? error;

  AuthState({this.user, this.isLoading = false, this.isInitializing = true, this.error});

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    bool? isInitializing,
    String? error,
    bool clearError = false,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      isInitializing: isInitializing ?? this.isInitializing,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState()) {
    _initialize();
  }

  Future<void> _initialize() async {
    state = state.copyWith(isInitializing: true);
    try {
      await ApiService.init(); // Load cookie & token

      // If token is missing or expired, clear session and redirect to login
      final currentToken = ApiService.token;
      if (currentToken == null || currentToken.isEmpty || ApiService.isTokenExpired(currentToken)) {
        debugPrint('--- [AUTH] Token is missing or expired on startup. Redirecting to login.');
        await AuthService.logout();
        state = AuthState(isInitializing: false);
        return;
      }

      // 1. Instant cached profile display
      final cached = await AuthService.getCachedProfile();
      if (cached != null) {
        state = state.copyWith(user: cached);
      }
      // 2. Fetch fresh profile from backend
      final user = await AuthService.fetchMe();
      state = state.copyWith(user: user, isInitializing: false);
    } catch (e) {
      debugPrint('--- [AUTH] Initialization error or session expired: $e');
      await AuthService.logout();
      state = AuthState(isInitializing: false);
    }
  }

  Future<void> refreshProfile() async {
    try {
      final user = await AuthService.fetchMe();
      state = state.copyWith(user: user);
    } catch (_) {}
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await AuthService.login(email, password);
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    await AuthService.logout();
    state = AuthState(isInitializing: false); // Reset state completely
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
