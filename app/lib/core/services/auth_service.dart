import 'package:shared_preferences/shared_preferences.dart';
import 'api_client.dart';

class AuthService {
  static const String _roleKey = 'user_role';

  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    final res = await ApiClient.post('/auth/register', {
      'full_name':              fullName,
      'email':                  email,
      'password':               password,
      'password_confirmation':  password,
      if (phone != null) 'phone': phone,
    }, auth: false);

    await ApiClient.saveToken(res['token'] as String);
    final role = (res['user'] as Map<String, dynamic>?)?['role'] as String? ?? 'owner';
    await _saveRole(role);
    return res;
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await ApiClient.post('/auth/login', {
      'email':    email,
      'password': password,
    }, auth: false);

    await ApiClient.saveToken(res['token'] as String);
    final role = (res['user'] as Map<String, dynamic>?)?['role'] as String? ?? 'owner';
    await _saveRole(role);
    return res;
  }

  static Future<void> logout() async {
    try {
      await ApiClient.post('/auth/logout', {});
    } finally {
      await ApiClient.clearToken();
      await _clearRole();
    }
  }

  static Future<void> forgotPassword(String email) async {
    await ApiClient.post('/auth/forgot-password', {'email': email}, auth: false);
  }

  /// Returns the saved role ('owner' | 'admin') or null if not logged in.
  static Future<String?> getSavedRole() async {
    final token = await ApiClient.getToken();
    if (token == null) return null;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_roleKey);
  }

  static Future<void> _saveRole(String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_roleKey, role);
  }

  static Future<void> _clearRole() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_roleKey);
  }
}
