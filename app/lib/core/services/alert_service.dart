import 'api_client.dart';

class AlertService {
  static Future<List<dynamic>> getAlerts() async {
    final res = await ApiClient.get('/alerts');
    return res['data'] as List<dynamic>;
  }

  static Future<void> markRead(int alertId) async {
    await ApiClient.put('/alerts/$alertId/read', {});
  }

  static Future<void> markAllRead() async {
    await ApiClient.put('/alerts/read-all', {});
  }
}
