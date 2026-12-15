import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/auth_api_service.dart';
import '../../data/services/secure_storage_service.dart';

// --- Service Providers ---

final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'Content-Type': 'application/json'},
  ));
});

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

final authApiServiceProvider = Provider<AuthApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return AuthApiService(dio);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    apiService: ref.watch(authApiServiceProvider),
    secureStorage: ref.watch(secureStorageProvider),
  );
});


enum AuthStatus {
  initial,      
  unauthenticated, 
  authenticating,  
  authenticated,   
  failure,         
}

/// Complete authentication state.
class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }
}

// --- Modern Riverpod Notifier ---

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    return const AuthState();
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  /// Check for existing session on app startup.
  Future<void> checkAuthStatus() async {
    state = const AuthState(status: AuthStatus.initial);
    
    try {
      final user = await _repository.getCurrentUser();
      if (user != null) {
        state = AuthState(status: AuthStatus.authenticated, user: user);
      } else {
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    } catch (e) {
      final hasToken = await _repository.isAuthenticated();
      if (hasToken) {
        state = const AuthState(status: AuthStatus.authenticated);
      } else {
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    }
  }

  /// Register a new user.
  Future<bool> register({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    state = const AuthState(status: AuthStatus.authenticating);
    
    try {
      final user = await _repository.register(
        displayName: displayName,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );
      state = AuthState(status: AuthStatus.authenticated, user: user);
      return true;
    } on AuthException catch (e) {
      state = AuthState(status: AuthStatus.failure, errorMessage: e.message);
      return false;
    } catch (e) {
      state = AuthState(
        status: AuthStatus.failure,
        errorMessage: 'Registration failed. Please try again.',
      );
      return false;
    }
  }

  /// Login with credentials.
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = const AuthState(status: AuthStatus.authenticating);
    
    try {
      final user = await _repository.login(
        email: email,
        password: password,
      );
      state = AuthState(status: AuthStatus.authenticated, user: user);
      return true;
    } on AuthException catch (e) {
      state = AuthState(status: AuthStatus.failure, errorMessage: e.message);
      return false;
    } catch (e) {
      state = AuthState(
        status: AuthStatus.failure,
        errorMessage: 'Login failed. Please try again.',
      );
      return false;
    }
  }

  /// Logout and clear session.
  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Clear error message (e.g., when user starts typing again).
  void clearError() {
    if (state.status == AuthStatus.failure) {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }
}

// Modern NotifierProvider
final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});

/// Convenience provider for just the auth status.
final authStatusProvider = Provider<AuthStatus>((ref) {
  return ref.watch(authNotifierProvider).status;
});

/// Convenience provider for the current user.
final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authNotifierProvider).user;
});

/// Convenience provider for whether user is authenticated.
final isAuthenticatedProvider = Provider<bool>((ref) {
  final status = ref.watch(authNotifierProvider).status;
  return status == AuthStatus.authenticated;
});