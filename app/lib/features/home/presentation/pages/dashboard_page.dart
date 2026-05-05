import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/ai_service.dart';
import '../../../../core/services/obd_bluetooth_service.dart';
import '../../../../core/services/vehicle_service.dart';
import '../../../../core/theme/app_design_tokens.dart';
import '../../../../shared/widgets/app_controls.dart';

/// Live dashboard shown after OBD-II is connected.
///
/// Reads live OBD values from [ObdBluetoothService] if a Bluetooth
/// connection is active, otherwise shows the last known / default values.
///
/// Every 60 seconds the current readings are sent to the AI prediction API.
/// The AI banner at the top tracks collection progress until the diagnosis
/// window is complete (5 readings), then switches to a diagnosis-ready state.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // ── AI prediction state ────────────────────────────────────────────────────
  String _aiStatus      = 'idle';
  int    _readingsCount = 0;
  Map<String, dynamic>? _lastDiagnosis;
  bool   _predicting    = false;

  // ── OBD readings ──────────────────────────────────────────────────────────
  double _rpm    = 0;
  double _speed  = 0;
  double _temp   = 0;
  double _batt   = 0;
  double _fuel   = 0;
  double _oil    = 0;

  // ── Vehicle & connection ──────────────────────────────────────────────────
  String _vehicleId = 'unknown';
  bool   _btConnected = false;

  Timer?            _aiTimer;
  Timer?            _btStatusTimer;
  StreamSubscription<ObdReading>? _obdSub;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    // Load the selected vehicle's ID to pass to the AI service. If the user
    // hasn't visited the Vehicles page yet, fall back to fetching their
    // vehicles list and auto-selecting the first one — otherwise predict
    // calls would short-circuit forever with vehicle_id = 'simulator'.
    int? selId = await VehicleService.getSelectedVehicleId();
    if (selId == null) {
      try {
        final vehicles = await VehicleService.getVehicles();
        if (vehicles.isNotEmpty) {
          selId = vehicles.first['id'] as int?;
          if (selId != null) {
            await VehicleService.setSelectedVehicleId(selId);
          }
        }
      } catch (_) {
        // Network/auth error — leave selId null; user must select manually.
      }
    }
    if (mounted) setState(() => _vehicleId = selId?.toString() ?? 'simulator');

    // Subscribe to live BT readings.
    _obdSub = ObdBluetoothService.instance.readings.listen(_onObdReading);

    // Reflect current connection state and keep it in sync every second.
    setState(() => _btConnected = ObdBluetoothService.instance.isConnected);
    _btStatusTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final current = ObdBluetoothService.instance.isConnected;
      if (current != _btConnected) setState(() => _btConnected = current);
    });

    _startAiTimer();
  }

  /// (Re)starts the periodic AI predict timer. Cancels any existing one so
  /// it is safe to call after a diagnosis has completed.
  void _startAiTimer() {
    _aiTimer?.cancel();
    _sendAiReading();
    _aiTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _sendAiReading(),
    );
  }

  void _onObdReading(ObdReading r) {
    if (!mounted) return;
    setState(() {
      _btConnected = true;
      _rpm   = r.rpm;
      _speed = r.speed;
      _temp  = r.coolantTemp;
      _batt  = r.batteryVoltage;
      _fuel  = r.fuelConsumption;
      _oil   = r.oilPressure;
    });
  }

  @override
  void dispose() {
    _aiTimer?.cancel();
    _btStatusTimer?.cancel();
    _obdSub?.cancel();
    super.dispose();
  }

  // ── AI prediction ──────────────────────────────────────────────────────────

  Future<void> _sendAiReading() async {
    if (_predicting) return;
    // Don't send placeholder zero readings to the AI before the user has
    // actually connected / started simulating — otherwise the engine sees
    // battery=0V, RPM=0 and instantly fires a false "Low Battery" alert.
    if (!_btConnected) return;
    setState(() => _predicting = true);

    final result = await AiService.predict(
      vehicleId:         _vehicleId,
      engineRpm:         _rpm,
      speed:             _speed,
      engineCoolantTemp: _temp,
      batteryVoltage:    _batt,
      fuelConsumption:   _fuel,
      oilPressurePsi:    _oil,
    );

    if (!mounted) {
      _predicting = false;
      return;
    }
    setState(() {
      final status = result['status'] as String? ?? 'offline';
      // Only update visible state on a real response; silently retry on offline.
      if (status != 'offline') {
        _aiStatus      = status;
        _readingsCount = result['readings_collected'] as int? ?? _readingsCount;
        if (status == 'ready') {
          _lastDiagnosis = result;
          // Diagnosis is final for this 5-reading window — stop the timer so
          // we don't keep hammering the AI engine and overwriting the result.
          _aiTimer?.cancel();
          _aiTimer = null;
        }
      }
      _predicting = false;
    });
  }

  void _openDiagnosis() =>
      Navigator.pushNamed(context, '/owner/diagnosis', arguments: _lastDiagnosis);

  // ── Scenario picker ────────────────────────────────────────────────────────

  /// Maps a scenario code (HEALTHY, OVERHEATING, …) to a short display label.
  String _scenarioLabel(String code) {
    return code
        .split('_')
        .map((w) => w.isEmpty ? w : w[0] + w.substring(1).toLowerCase())
        .join(' ');
  }

  IconData _scenarioIcon(String code) {
    switch (code) {
      case 'HEALTHY':                    return Icons.check_circle_outline;
      case 'OVERHEATING':                return Icons.local_fire_department_outlined;
      case 'LOW_BATTERY':                return Icons.battery_alert_outlined;
      case 'LOW_OIL_PRESSURE':           return Icons.oil_barrel_outlined;
      case 'RPM_INSTABILITY':            return Icons.show_chart_rounded;
      case 'EXCESSIVE_FUEL_CONSUMPTION': return Icons.local_gas_station_outlined;
      case 'TRANSMISSION_SLIP':          return Icons.settings_input_component_outlined;
      default:                           return Icons.tune_rounded;
    }
  }

  Future<void> _pickScenarioAndSimulate() async {
    final scenarios = await ObdBluetoothService.fetchScenarios();
    if (!mounted) return;

    final active = ObdBluetoothService.instance.isSimulating
        ? ObdBluetoothService.instance.currentSimulationScenario
        : null;

    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.stroke,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Choose a simulation scenario',
                    style: AppTextStyles.heading.copyWith(fontSize: 18)),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'The Python OBD simulator will stream readings matching this '
                  'profile. Switch any time — the diagnosis window rolls over '
                  'automatically.',
                  style: AppTextStyles.bodyMuted,
                ),
                const SizedBox(height: AppSpacing.md),
                for (final s in scenarios)
                  ListTile(
                    leading: Icon(_scenarioIcon(s),
                        color: s == active
                            ? AppColors.primaryDark
                            : AppColors.textMuted),
                    title: Text(_scenarioLabel(s)),
                    trailing: s == active
                        ? const Icon(Icons.radio_button_checked,
                            color: AppColors.primaryDark)
                        : const Icon(Icons.radio_button_off,
                            color: AppColors.stroke),
                    onTap: () => Navigator.pop(ctx, s),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    if (picked == null || !mounted) return;

    ObdBluetoothService.instance.simulateConnection(picked);
    setState(() {
      _btConnected   = true;
      // Reset AI banner so the user sees fresh collection progress for the
      // newly selected scenario.
      _aiStatus      = 'idle';
      _readingsCount = 0;
      _lastDiagnosis = null;
    });
    // Restart the predict timer — the previous run may have stopped after
    // returning a "ready" diagnosis.
    _startAiTimer();
  }

  // ── AI status banner ───────────────────────────────────────────────────────

  Widget _aiBanner() {
    // Don't show any AI banner until the user is actually connected/simulating.
    if (!_btConnected && _aiStatus != 'ready') return const SizedBox.shrink();

    switch (_aiStatus) {
      case 'collecting':
        return _banner(
          color: const Color(0xFFFFF8E1),
          border: const Color(0xFFFFD54F),
          icon: Icons.hourglass_top_rounded,
          iconColor: const Color(0xFFF9A825),
          text: 'Collecting readings: $_readingsCount / 5  •  next in ~60 s',
        );
      case 'ready':
        final alert = _lastDiagnosis?['alert_required'] == true;
        return GestureDetector(
          onTap: _openDiagnosis,
          child: _banner(
            color: alert ? const Color(0xFFFFEBEE) : const Color(0xFFE8F5E9),
            border: alert ? AppColors.danger : AppColors.success,
            icon: alert
                ? Icons.warning_amber_rounded
                : Icons.check_circle_outline,
            iconColor: alert ? AppColors.danger : AppColors.success,
            text: alert
                ? 'Alert: ${_lastDiagnosis?['alert_type'] ?? 'Issue detected'} — tap to view'
                : 'Diagnosis complete — tap to view',
          ),
        );
      case 'offline':
        return _banner(
          color: const Color(0xFFF5F5F5),
          border: AppColors.stroke,
          icon: Icons.cloud_off_rounded,
          iconColor: AppColors.textMuted,
          text: 'AI service unreachable — retrying every 60 s',
        );
      default:
        return _banner(
          color: AppColors.surface,
          border: AppColors.stroke,
          icon: Icons.sensors,
          iconColor: AppColors.textMuted,
          text: 'Connecting to AI diagnostic service…',
        );
    }
  }

  Widget _banner({
    required Color color,
    required Color border,
    required IconData icon,
    required Color iconColor,
    required String text,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: iconColor,
              ),
            ),
          ),
          if (_predicting)
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 1.5),
            ),
        ],
      ),
    );
  }

  Widget _pillButton({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: Colors.white),
          ),
        ],
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBottom,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              // BT connection pill (full-width row) + action buttons (second row)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Status pill ───────────────────────────────────────────
                  GestureDetector(
                    onTap: _btConnected
                        ? null
                        : () => Navigator.pushNamed(
                            context, '/owner/obd-connection'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: _btConnected
                            ? AppColors.success
                            : const Color(0xFFFFB300),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _btConnected
                                ? Icons.check_circle
                                : Icons.bluetooth_disabled,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _btConnected
                                ? AppStrings.obdConnected
                                : AppStrings.obdNotConnected,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // ── Action buttons ────────────────────────────────────────
                  if (!_btConnected) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Center(
                      child: GestureDetector(
                        onTap: _pickScenarioAndSimulate,
                        child: _pillButton(
                          icon: Icons.play_circle_outline,
                          label: 'Simulate',
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ] else if (ObdBluetoothService.instance.isSimulating) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: _pickScenarioAndSimulate,
                          child: _pillButton(
                            icon: Icons.tune_rounded,
                            label: _scenarioLabel(
                                ObdBluetoothService.instance.currentSimulationScenario),
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            ObdBluetoothService.instance.stopSimulation();
                            setState(() {
                              _btConnected   = false;
                              _aiStatus      = 'idle';
                              _readingsCount = 0;
                              _lastDiagnosis = null;
                            });
                          },
                          child: _pillButton(
                            icon: Icons.stop_circle_outlined,
                            label: 'Stop',
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              // AI status banner
              _aiBanner(),

              // Metrics card
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.card,
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: GridView.count(
                          crossAxisCount: 2,
                          crossAxisSpacing: AppSpacing.md,
                          mainAxisSpacing: AppSpacing.md,
                          childAspectRatio: 1.7,
                          children: [
                            _MetricTile(
                              icon: Icons.thermostat,
                              title: AppStrings.temperature,
                              value: '${_temp.toStringAsFixed(1)} °C',
                            ),
                            _MetricTile(
                              icon: Icons.speed,
                              title: AppStrings.rpm,
                              value: _rpm.toStringAsFixed(0),
                            ),
                            _MetricTile(
                              icon: Icons.route,
                              title: AppStrings.speed,
                              value: '${_speed.toStringAsFixed(1)} kph',
                            ),
                            _MetricTile(
                              icon: Icons.battery_5_bar,
                              title: AppStrings.battery,
                              value: '${_batt.toStringAsFixed(1)} V',
                            ),
                            _MetricTile(
                              icon: Icons.local_gas_station,
                              title: AppStrings.fuel,
                              value: '${_fuel.toStringAsFixed(1)} L/100km',
                            ),
                            _MetricTile(
                              icon: Icons.oil_barrel,
                              title: AppStrings.oilPressure,
                              value: '${_oil.toStringAsFixed(0)} PSI',
                            ),
                          ],
                        ),
                      ),

                      // Alert strip
                      if (_aiStatus == 'ready' &&
                          _lastDiagnosis?['alert_required'] == true)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            _lastDiagnosis?['alert_type'] as String? ??
                                'Malfunction detected',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),

                      const SizedBox(height: AppSpacing.sm),
                      AppPrimaryButton(
                        label: AppStrings.diagnosis,
                        onPressed: _openDiagnosis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 1) Navigator.pushNamed(context, '/features');
          if (index == 2) Navigator.pushNamed(context, '/owner/vehicles');
          if (index == 3) Navigator.pushNamed(context, '/owner/profile');
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined),         label: ''),
          NavigationDestination(icon: Icon(Icons.grid_view_rounded),     label: ''),
          NavigationDestination(icon: Icon(Icons.directions_car_outlined), label: ''),
          NavigationDestination(icon: Icon(Icons.person_outline),        label: ''),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String   title;
  final String   value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppColors.textMuted),
          const SizedBox(height: 2),
          Flexible(
              child: Text(title,
                  style: AppTextStyles.bodyMuted,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis)),
          const SizedBox(height: 2),
          Flexible(
              child: Text(value,
                  style: AppTextStyles.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
