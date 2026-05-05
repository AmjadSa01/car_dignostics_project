import 'api_client.dart';

class DtcService {
  static Future<List<dynamic>> getDtcCodes({String lang = 'en'}) async {
    final res = await ApiClient.get('/dtc-codes', query: {'lang': lang});
    return res['data'] as List<dynamic>;
  }

  static Future<Map<String, dynamic>> getDtcCode(
    String code, {
    String lang = 'en',
  }) async {
    final res = await ApiClient.get('/dtc-codes/$code', query: {'lang': lang});
    return res['data'] as Map<String, dynamic>;
  }
}
