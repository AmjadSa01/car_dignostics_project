import 'package:shared_preferences/shared_preferences.dart';
import 'api_client.dart';

class VehicleService {
  static Future<List<dynamic>> getVehicles() async {
    final res = await ApiClient.get('/vehicles');
    return res['data'] as List<dynamic>;
  }

  static Future<Map<String, dynamic>> addVehicle({
    String? vin,
    String? nickname,
    String? make,
    String? model,
    int? modelYear,
    String? fuelType,
  }) async {
    final res = await ApiClient.post('/vehicles', {
      if (vin != null) 'vin': vin,
      if (nickname != null) 'nickname': nickname,
      if (make != null) 'make': make,
      if (model != null) 'model': model,
      if (modelYear != null) 'model_year': modelYear,
      if (fuelType != null) 'fuel_type': fuelType,
    });
    return res['data'] as Map<String, dynamic>;
  }

  // ── Selected vehicle (persisted locally) ────────────────────────────────────

  static const String _selectedKey = 'selected_vehicle_id';

  static Future<int?> getSelectedVehicleId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_selectedKey);
  }

  static Future<void> setSelectedVehicleId(int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_selectedKey, id);
  }
}
