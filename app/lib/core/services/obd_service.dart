import 'api_client.dart';

class ObdService {
  static Future<List<dynamic>> getDevices() async {
    final res = await ApiClient.get('/obd/devices');
    return res['data'] as List<dynamic>;
  }

  static Future<Map<String, dynamic>> registerDevice({
    required String deviceUid,
    required String displayName,
    required String connectionType, // 'bluetooth' | 'wifi'
    int? vehicleId,
    String? macAddress,
  }) async {
    final res = await ApiClient.post('/obd/devices', {
      'device_uid':      deviceUid,
      'display_name':    displayName,
      'connection_type': connectionType,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (macAddress != null) 'mac_address': macAddress,
    });
    return res['data'] as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> startSession({
    required int vehicleId,
    required int obdDeviceId,
  }) async {
    final res = await ApiClient.post('/obd/sessions/start', {
      'vehicle_id':    vehicleId,
      'obd_device_id': obdDeviceId,
    });
    return res['data'] as Map<String, dynamic>;
  }

  static Future<void> endSession(int sessionId) async {
    await ApiClient.put('/obd/sessions/$sessionId/end', {});
  }

  static Future<void> sendReading({
    required int sessionId,
    required String capturedAt,
    int? rpm,
    double? engineTemperatureC,
    double? oilPressurePsi,
    double? speedKph,
    double? batteryVoltageV,
    double? fuelConsumption,
    Map<String, dynamic>? rawPayload,
  }) async {
    await ApiClient.post('/obd/readings', {
      'session_id':   sessionId,
      'captured_at':  capturedAt,
      if (rpm != null) 'rpm': rpm,
      if (engineTemperatureC != null) 'engine_temperature_c': engineTemperatureC,
      if (oilPressurePsi != null) 'oil_pressure_psi': oilPressurePsi,
      if (speedKph != null) 'speed_kph': speedKph,
      if (batteryVoltageV != null) 'battery_voltage_v': batteryVoltageV,
      if (fuelConsumption != null) 'fuel_consumption_l_per_100km': fuelConsumption,
      if (rawPayload != null) 'raw_payload': rawPayload,
    });
  }

  static Future<Map<String, dynamic>?> getLatestReading(int vehicleId) async {
    final res = await ApiClient.get('/obd/readings/latest', query: {
      'vehicle_id': vehicleId.toString(),
    });
    return res['data'] as Map<String, dynamic>?;
  }
}
