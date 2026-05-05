import 'api_client.dart';

class DiagnosisService {
  static Future<List<dynamic>> getDiagnoses() async {
    final res = await ApiClient.get('/diagnoses');
    return res['data'] as List<dynamic>;
  }

  static Future<Map<String, dynamic>> getDiagnosis(int id) async {
    final res = await ApiClient.get('/diagnoses/$id');
    return res['data'] as Map<String, dynamic>;
  }
}
