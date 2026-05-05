import 'api_client.dart';

class ProfileService {
  static Future<Map<String, dynamic>> getProfile() async {
    final res = await ApiClient.get('/profile');
    return res['data'] as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    String? phone,
    String? preferredLanguage,
    String? themePreference,
  }) async {
    final body = <String, dynamic>{
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (preferredLanguage != null) 'preferred_language': preferredLanguage,
      if (themePreference != null) 'theme_preference': themePreference,
    };
    final res = await ApiClient.put('/profile', body);
    return res['data'] as Map<String, dynamic>;
  }

  static Future<void> deleteAccount() async {
    await ApiClient.delete('/profile');
    await ApiClient.clearToken();
  }
}
