// lib/core/storage/secure_storage.dart
import 'dart:convert';

/// Extracts the user ID from the JWT stored by the existing secure storage.
/// Accepts the token getter function so it works with any storage wrapper.
class SecureStorageHelper {
  final Future<String?> Function() _getToken;

  SecureStorageHelper(this._getToken);

  /// Parse the JWT payload and extract the user ID.
  Future<String?> getCurrentUserId() async {
    final token = await _getToken();
    if (token == null || token.isEmpty) return null;

    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      // base64url-decode the payload segment
      final normalized = base64Url.normalize(parts[1]);
      final bytes = base64Url.decode(normalized);
      final jsonMap = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;

      final id = jsonMap['userId'] ?? jsonMap['id'] ?? jsonMap['sub'];
      return id?.toString();
    } catch (e) {
      return null;
    }
  }
}