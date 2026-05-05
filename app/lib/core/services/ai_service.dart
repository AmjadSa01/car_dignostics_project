import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'api_client.dart';

/// Wrapper for the AI prediction service.
///
/// Calls the Python FastAPI directly at `POST {aiBaseUrl}/api/v1/predict`.
/// Per the AI-api.txt contract, the server buffers per-vehicle readings and
/// returns:
///   - readings 1–4: { "status": "collecting", "readings_collected": N,
///                     "diagnosis": null, ... }
///   - reading 5+ : { "status": "ready", "readings_collected": 5,
///                     "diagnosis": "...", "confidence": 0.87,
///                     "alert_required": true, "alert_type": "..." }
///
/// On network failure returns a safe offline response so the UI keeps working.
class AiService {
  /// Base URL of the Python FastAPI diagnosis server.
  ///
  /// Use the host's LAN IP (not 127.0.0.1) so it's reachable from physical
  /// devices and the Android emulator. Web/desktop on the same machine can
  /// also use 127.0.0.1.
  static const String aiBaseUrl = 'http://172.20.10.9:8001';

  static Future<Map<String, dynamic>> predict({
    required String vehicleId,
    required double engineRpm,
    required double speed,
    required double engineCoolantTemp,
    double? oilPressurePsi,
    double? batteryVoltage,
    double? fuelConsumption,
  }) async {
    if (vehicleId.isEmpty) {
      debugPrint('[AiService] skipped — empty vehicle_id');
      return _offline();
    }

    final reading = <String, dynamic>{
      'ENGINE_RPM':          engineRpm,
      'SPEED':               speed,
      'ENGINE_COOLANT_TEMP': engineCoolantTemp,
      'timestamp_ms':        DateTime.now().millisecondsSinceEpoch,
      if (oilPressurePsi  != null) 'OIL_PRESSURE_PSI': oilPressurePsi,
      if (batteryVoltage  != null) 'BATTERY_VOLTAGE':  batteryVoltage,
      if (fuelConsumption != null) 'FUEL_CONSUMPTION': fuelConsumption,
    };

    final uri = Uri.parse('$aiBaseUrl/api/v1/predict');
    debugPrint('[AiService] POST $uri  vehicle=$vehicleId  '
        'RPM=${engineRpm.toStringAsFixed(0)}  '
        'TEMP=${engineCoolantTemp.toStringAsFixed(1)}  '
        'OIL=${oilPressurePsi?.toStringAsFixed(1)}  '
        'BATT=${batteryVoltage?.toStringAsFixed(2)}');

    try {
      final res = await http.post(
        uri,
        headers: const {
          'Content-Type': 'application/json',
          'Accept':       'application/json',
        },
        body: jsonEncode({
          'vehicle_id': vehicleId,
          'reading':    reading,
        }),
      ).timeout(const Duration(seconds: 10));

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        debugPrint('[AiService] ← $body');

        // When the 5-reading window completes, persist the result to Laravel
        // so it shows up in the diagnoses history / alerts page.
        if (body['status'] == 'ready') {
          await _persistResult(vehicleId: vehicleId, result: body);
        }
        return body;
      }
      debugPrint('[AiService] HTTP ${res.statusCode}: ${res.body}');
    } catch (e) {
      debugPrint('[AiService] ERROR $e');
    }
    return _offline();
  }

  /// Forwards a "ready" Python diagnosis to Laravel so it gets saved to
  /// `ai_diagnoses` (always) and `malfunctions` + `alerts` (when an alert
  /// is required). Best-effort — failures are logged but do not break the
  /// dashboard's view of the result.
  static Future<void> _persistResult({
    required String vehicleId,
    required Map<String, dynamic> result,
  }) async {
    // vehicle_id is optional on the backend — send the integer id when we
    // have one, otherwise null so the row is still saved.
    final id = int.tryParse(vehicleId);
    try {
      final body = await ApiClient.post('/ai/save-result', {
        'vehicle_id':     id,
        'diagnosis':      result['diagnosis'],
        'confidence':     result['confidence'],
        'alert_required': result['alert_required'] ?? false,
        'alert_type':     result['alert_type'],
        'explanation':    result['explanation'],
      });
      debugPrint('[AiService] saved → $body');
    } catch (e) {
      debugPrint('[AiService] save-result ERROR $e');
    }
  }

  static Map<String, dynamic> _offline() => const {
        'status':             'offline',
        'readings_collected': 0,
        'diagnosis':          null,
      };
}
