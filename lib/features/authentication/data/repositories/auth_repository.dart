import '../models/user_model.dart';
import '../services/auth_api_service.dart';
import '../services/secure_storage_service.dart';

class AuthRepository {
  final AuthApiService _apiService;
  final SecureStorageService _secureStorage;

  AuthRepository({
    required AuthApiService apiService,
    required SecureStorageService secureStorage,
  })  : _apiService = apiService,
        _secureStorage = secureStorage;

  /// Register a new user and store their token.
  Future<UserModel> register({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final response = await _apiService.register(
      displayName: displayName,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
    );
    
    await _secureStorage.saveToken(response.token);
    return response.user;
  }

  /// Login and store the authentication token.
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.login(
      email: email,
      password: password,
    );
    
    await _secureStorage.saveToken(response.token);
    return response.user;
  }

  /// Logout by clearing the stored token.
  Future<void> logout() async {
    await _secureStorage.deleteToken();
  }

  /// Check if user is currently authenticated.
  Future<bool> isAuthenticated() async {
    return await _secureStorage.hasToken();
  }

  /// Get the current authenticated user from backend.
  /// Used for session restoration.
  Future<UserModel?> getCurrentUser() async {
    final token = await _secureStorage.getToken();
    if (token == null) return null;
    
    try {
      return await _apiService.getCurrentUser(token);
    } on AuthException catch (e) {
      if (e.code == AuthErrorCode.unauthorized) {
        // Token expired or invalid — clear it
        await _secureStorage.deleteToken();
        return null;
      }
      rethrow;
    }
  }

  /// Get the raw token for attaching to API requests.
  Future<String?> getToken() async {
    return await _secureStorage.getToken();
  }
}