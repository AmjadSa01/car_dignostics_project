import 'api_client.dart';

class MalfunctionService {
  static Future<List<dynamic>> getMalfunctions() async {
    final res = await ApiClient.get('/malfunctions');
    return res['data'] as List<dynamic>;
  }

  static Future<Map<String, dynamic>> getMalfunction(int id) async {
    final res = await ApiClient.get('/malfunctions/$id');
    return res['data'] as Map<String, dynamic>;
  }
}
