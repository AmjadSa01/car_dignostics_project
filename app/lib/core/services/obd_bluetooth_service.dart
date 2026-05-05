import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';

/// A single snapshot of OBD-II sensor values.
class ObdReading {
  final double rpm;
  final double speed;
  final double coolantTemp;
  final double batteryVoltage;
  final double oilPressure;
  final double fuelConsumption;

  const ObdReading({
    required this.rpm,
    required this.speed,
    required this.coolantTemp,
    required this.batteryVoltage,
    required this.oilPressure,
    required this.fuelConsumption,
  });
}

/// Singleton service that manages ELM327 Bluetooth OBD-II communication.
///
/// Usage:
///   await ObdBluetoothService.instance.requestPermissions();
///   final devices = await ObdBluetoothService.instance.getPairedDevices();
///   await ObdBluetoothService.instance.connect(devices.first);
///   ObdBluetoothService.instance.readings.listen((r) => ...);
class ObdBluetoothService {
  ObdBluetoothService._();
  static final instance = ObdBluetoothService._();

  BluetoothConnection? _connection;
  final _readingCtrl = StreamController<ObdReading>.broadcast();

  /// Stream of live OBD readings. Emits every 2 seconds when connected or simulating.
  Stream<ObdReading> get readings => _readingCtrl.stream;

  bool _simulating = false;
  bool get isSimulating => _simulating;
  bool get isConnected => (_connection?.isConnected ?? false) || _simulating;

  /// Active simulation scenario name (e.g. 'HEALTHY', 'OVERHEATING'). Only
  /// meaningful while [isSimulating] is true.
  String get currentSimulationScenario => _simulationScenario;

  Timer?  _pollTimer;
  String  _buffer     = '';
  Completer<String>? _responseCompleter;

  // ── Permissions ─────────────────────────────────────────────────────────────

  Future<bool> requestPermissions() async {
    final statuses = await [
      Permission.bluetooth,
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
      Permission.location,
    ].request();
    return statuses.values.every((s) => s.isGranted || s.isLimited);
  }

  // ── Device discovery ─────────────────────────────────────────────────────────

  Future<List<BluetoothDevice>> getPairedDevices() async {
    return FlutterBluetoothSerial.instance.getBondedDevices();
  }

  // ── Connection ───────────────────────────────────────────────────────────────

  Future<void> connect(BluetoothDevice device) async {
    if (isConnected) await disconnect();

    _connection = await BluetoothConnection.toAddress(device.address);

    _connection!.input!.listen(
      _onData,
      onDone: () {
        _pollTimer?.cancel();
        _connection = null;
      },
    );

    await _initElm327();
    _startPolling();
  }

  Future<void> disconnect() async {
    _pollTimer?.cancel();
    try {
      await _connection?.close();
    } catch (_) {}
    _connection = null;
  }

  // ── Simulation ───────────────────────────────────────────────────────────────

  // Python simulation API – same host/port as AiService.
  // Android emulator: 10.0.2.2 → host 127.0.0.1.
  // Real device / desktop: replace with the dev machine's LAN IP.
  static const String _simBase = 'http://192.168.154.126:8000/api/v1';
  static const String _simulateUrl  = '$_simBase/simulate/reading';
  static const String _scenariosUrl = '$_simBase/scenarios';

  final _rng = Random();
  String _simulationScenario = 'HEALTHY';

  /// Starts emitting OBD readings every 2 seconds for the given scenario.
  ///
  /// If the simulation is already running, the active scenario is switched
  /// in-place — the rolling diagnosis window will pick up the new pattern
  /// over the next few readings.
  ///
  /// Readings are fetched from the Python simulation API when reachable;
  /// falls back to local generation so the UI never stalls.
  void simulateConnection([String scenario = 'HEALTHY']) {
    _simulationScenario = scenario;
    if (_simulating) return;

    _simulating = true;
    _pollTimer?.cancel();
    _emitSimulatedReading();
    _pollTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _emitSimulatedReading(),
    );
  }

  void stopSimulation() {
    _simulating = false;
    _pollTimer?.cancel();
  }

  /// Fetches the list of available simulation scenarios from the Python API.
  /// Returns a built-in fallback list if the server is unreachable so the
  /// scenario picker still works offline.
  static Future<List<String>> fetchScenarios() async {
    debugPrint('[ObdService] GET $_scenariosUrl');
    try {
      final res = await http
          .get(Uri.parse(_scenariosUrl))
          .timeout(const Duration(seconds: 5));
      debugPrint('[ObdService] ← ${res.statusCode}  body=${res.body}');
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        final list = (body['scenarios'] as List?)?.cast<String>();
        if (list != null && list.isNotEmpty) return list;
      }
    } catch (e) {
      debugPrint('[ObdService] fetchScenarios ERROR $e');
    }
    return const [
      'HEALTHY',
      'OVERHEATING',
      'LOW_BATTERY',
      'LOW_OIL_PRESSURE',
      'RPM_INSTABILITY',
      'EXCESSIVE_FUEL_CONSUMPTION',
      'TRANSMISSION_SLIP',
    ];
  }

  Future<void> _emitSimulatedReading() async {
    if (_readingCtrl.isClosed) return;
    final reading = await _fetchSimulatedReading() ?? _fakeReading();
    if (!_readingCtrl.isClosed) _readingCtrl.add(reading);
  }

  /// Fetches one reading from the Python API. Returns null on any error.
  Future<ObdReading?> _fetchSimulatedReading() async {
    debugPrint('[ObdService] POST $_simulateUrl  scenario=$_simulationScenario');
    try {
      final res = await http
          .post(
            Uri.parse(_simulateUrl),
            headers: const {
              'Content-Type': 'application/json',
              'Accept':       'application/json',
            },
            body: jsonEncode({
              'vehicle_id': 'simulator',
              'scenario':   _simulationScenario,
            }),
          )
          .timeout(const Duration(seconds: 5));

      debugPrint('[ObdService] ← ${res.statusCode}  body=${res.body}');
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final body    = jsonDecode(res.body) as Map<String, dynamic>;
        final reading = body['reading']      as Map<String, dynamic>;
        return ObdReading(
          rpm:             (reading['ENGINE_RPM']          as num).toDouble(),
          speed:           (reading['SPEED']               as num).toDouble(),
          coolantTemp:     (reading['ENGINE_COOLANT_TEMP'] as num).toDouble(),
          batteryVoltage:  (reading['BATTERY_VOLTAGE']     as num).toDouble(),
          oilPressure:     (reading['OIL_PRESSURE_PSI']    as num).toDouble(),
          fuelConsumption: (reading['FUEL_CONSUMPTION']    as num).toDouble(),
        );
      }
    } catch (e) {
      debugPrint('[ObdService] _fetchSimulatedReading ERROR $e → using local fallback');
    }
    return null;
  }

  /// Local fallback used when the Python API is not reachable.
  ObdReading _fakeReading() {
    double vary(double base, double range) =>
        base + (_rng.nextDouble() * range * 2 - range);

    return ObdReading(
      rpm:             vary(1400, 300).clamp(700, 6500),
      speed:           vary(45, 15).clamp(0, 120),
      coolantTemp:     vary(90, 5).clamp(60, 130),
      batteryVoltage:  vary(14.0, 0.3).clamp(10.0, 16.0),
      oilPressure:     vary(35, 5).clamp(10, 80),
      fuelConsumption: vary(9.0, 1.5).clamp(3.0, 30.0),
    );
  }

  // ── ELM327 initialisation ────────────────────────────────────────────────────

  Future<void> _initElm327() async {
    await _sendCmd('AT Z');
    await Future.delayed(const Duration(milliseconds: 1500));
    await _sendCmd('AT E0');
    await Future.delayed(const Duration(milliseconds: 300));
    await _sendCmd('AT L0');
    await Future.delayed(const Duration(milliseconds: 300));
    await _sendCmd('AT SP 0');
    await Future.delayed(const Duration(milliseconds: 300));
  }

  // ── Polling ──────────────────────────────────────────────────────────────────

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) => _pollAllPids());
  }

  Future<void> _pollAllPids() async {
    if (!isConnected) return;
    try {
      final rpmRaw   = await _sendCmd('01 0C');
      final spdRaw   = await _sendCmd('01 0D');
      final tmpRaw   = await _sendCmd('01 05');
      final voltRaw  = await _sendCmd('01 42');

      final reading = ObdReading(
        rpm:            _parseRpm(rpmRaw),
        speed:          _parseSpeed(spdRaw),
        coolantTemp:    _parseCoolant(tmpRaw),
        batteryVoltage: _parseVoltage(voltRaw),
        // Standard OBD-II has no universal oil pressure PID on basic adapters.
        // Many vehicles expose it via manufacturer-specific PIDs (mode 21/22).
        // We leave it at a safe default unless your adapter supports it.
        oilPressure:    30.0,
        fuelConsumption: 8.5,
      );

      if (!_readingCtrl.isClosed) _readingCtrl.add(reading);
    } catch (_) {
      // Skip failed poll cycle; do not crash the service.
    }
  }

  // ── Serial I/O ───────────────────────────────────────────────────────────────

  void _onData(Uint8List data) {
    _buffer += String.fromCharCodes(data);
    if (_buffer.contains('>')) {
      final response = _buffer.replaceAll('>', '').trim();
      _buffer = '';
      _responseCompleter?.complete(response);
      _responseCompleter = null;
    }
  }

  Future<String> _sendCmd(String cmd) async {
    if (_connection == null || !_connection!.isConnected) return '';
    _responseCompleter = Completer<String>();
    _connection!.output.add(Uint8List.fromList('$cmd\r'.codeUnits));
    await _connection!.output.allSent;
    return _responseCompleter!.future.timeout(
      const Duration(seconds: 3),
      onTimeout: () => '',
    );
  }

  // ── PID parsers ──────────────────────────────────────────────────────────────

  /// RPM — PID 01 0C — formula: ((A*256)+B) / 4
  double _parseRpm(String raw) {
    final b = _bytes(raw, '41 0C');
    if (b.length < 2) return 0;
    return ((b[0] * 256) + b[1]) / 4.0;
  }

  /// Vehicle speed — PID 01 0D — formula: A (km/h)
  double _parseSpeed(String raw) {
    final b = _bytes(raw, '41 0D');
    return b.isEmpty ? 0 : b[0].toDouble();
  }

  /// Engine coolant temp — PID 01 05 — formula: A − 40 (°C)
  double _parseCoolant(String raw) {
    final b = _bytes(raw, '41 05');
    return b.isEmpty ? 0 : (b[0] - 40).toDouble();
  }

  /// Control module voltage — PID 01 42 — formula: ((A*256)+B) / 1000 (V)
  double _parseVoltage(String raw) {
    final b = _bytes(raw, '41 42');
    if (b.length < 2) return 0;
    return ((b[0] * 256) + b[1]) / 1000.0;
  }

  List<int> _bytes(String raw, String header) {
    final clean = raw.toUpperCase().replaceAll(RegExp(r'[\r\n]'), ' ');
    final idx = clean.indexOf(header);
    if (idx < 0) return [];
    return clean
        .substring(idx + header.length)
        .trim()
        .split(' ')
        .where((s) => s.isNotEmpty)
        .map((s) => int.tryParse(s, radix: 16) ?? 0)
        .toList();
  }
}
