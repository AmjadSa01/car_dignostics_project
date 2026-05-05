import 'api_client.dart';

class AdminService {
  // ── Users ────────────────────────────────────────────────────────────────────

  static Future<List<dynamic>> getUsers() async {
    final res = await ApiClient.get('/admin/users');
    return res['data'] as List<dynamic>;
  }

  static Future<Map<String, dynamic>> createUser({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    final res = await ApiClient.post('/admin/users', {
      'full_name': fullName,
      'email':     email,
      'password':  password,
      if (phone != null) 'phone': phone,
    });
    return res['data'] as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> updateUser(
    int id, {
    String? fullName,
    String? phone,
    String? email,
    String? accountStatus,
  }) async {
    final res = await ApiClient.put('/admin/users/$id', {
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (accountStatus != null) 'account_status': accountStatus,
    });
    return res['data'] as Map<String, dynamic>;
  }

  static Future<void> deleteUser(int id) async {
    await ApiClient.delete('/admin/users/$id');
  }

  // ── Alerts ───────────────────────────────────────────────────────────────────

  static Future<List<dynamic>> getAlerts() async {
    final res = await ApiClient.get('/admin/alerts');
    return res['data'] as List<dynamic>;
  }

  // ── Malfunctions ─────────────────────────────────────────────────────────────

  static Future<List<dynamic>> getMalfunctions() async {
    final res = await ApiClient.get('/admin/malfunctions');
    return res['data'] as List<dynamic>;
  }

  // ── DTC Codes ────────────────────────────────────────────────────────────────

  static Future<List<dynamic>> getDtcCodes() async {
    final res = await ApiClient.get('/admin/dtc-codes');
    return res['data'] as List<dynamic>;
  }

  static Future<Map<String, dynamic>> createDtcCode({
    required String code,
    required String defaultTitle,
    required String defaultDescription,
    required String defaultSeverity,
    String? defaultRecommendedAction,
  }) async {
    final res = await ApiClient.post('/admin/dtc-codes', {
      'code':                        code,
      'default_title':               defaultTitle,
      'default_description':         defaultDescription,
      'default_severity':            defaultSeverity,
      if (defaultRecommendedAction != null)
        'default_recommended_action': defaultRecommendedAction,
    });
    return res['data'] as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> updateDtcCode(
    int id, {
    String? defaultTitle,
    String? defaultDescription,
    String? defaultSeverity,
    String? defaultRecommendedAction,
  }) async {
    final res = await ApiClient.put('/admin/dtc-codes/$id', {
      if (defaultTitle != null)             'default_title':               defaultTitle,
      if (defaultDescription != null)       'default_description':         defaultDescription,
      if (defaultSeverity != null)          'default_severity':            defaultSeverity,
      if (defaultRecommendedAction != null) 'default_recommended_action':  defaultRecommendedAction,
    });
    return res['data'] as Map<String, dynamic>;
  }

  static Future<void> deleteDtcCode(int id) async {
    await ApiClient.delete('/admin/dtc-codes/$id');
  }
}
