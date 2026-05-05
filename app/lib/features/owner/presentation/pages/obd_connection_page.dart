import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/obd_bluetooth_service.dart';
import '../../../../shared/widgets/app_controls.dart';

class ObdConnectionPage extends StatefulWidget {
  const ObdConnectionPage({super.key});

  @override
  State<ObdConnectionPage> createState() => _ObdConnectionPageState();
}

class _ObdConnectionPageState extends State<ObdConnectionPage> {
  final _bt = ObdBluetoothService.instance;

  List<BluetoothDevice> _devices    = [];
  BluetoothDevice?      _connecting;
  bool _scanning = false;

  @override
  void initState() {
    super.initState();
    _startWithPermission();
  }

  // ── Permission flow ──────────────────────────────────────────────────────────

  Future<void> _startWithPermission() async {
    final status = await _checkPermissions();

    if (status == _PermissionStatus.granted) {
      _scanDevices();
      return;
    }

    if (status == _PermissionStatus.permanentlyDenied) {
      _showPermanentlyDeniedDialog();
      return;
    }

    // Not yet asked — show rationale first.
    final proceed = await _showRationaleSheet();
    if (!mounted) return;

    if (!proceed) return;

    final granted = await _bt.requestPermissions();
    if (!mounted) return;

    if (granted) {
      _scanDevices();
    } else {
      final newStatus = await _checkPermissions();
      if (newStatus == _PermissionStatus.permanentlyDenied) {
        _showPermanentlyDeniedDialog();
      }
    }
  }

  Future<_PermissionStatus> _checkPermissions() async {
    final btConnect = await Permission.bluetoothConnect.status;
    final btScan    = await Permission.bluetoothScan.status;

    if (btConnect.isPermanentlyDenied || btScan.isPermanentlyDenied) {
      return _PermissionStatus.permanentlyDenied;
    }
    if (btConnect.isGranted && btScan.isGranted) {
      return _PermissionStatus.granted;
    }
    return _PermissionStatus.notDetermined;
  }

  /// Shows a bottom sheet explaining why Bluetooth is needed.
  /// Returns true if the user taps "Allow".
  Future<bool> _showRationaleSheet() async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8EDF8),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.bluetooth_rounded,
                size: 36,
                color: Color(0xFF445A90),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Bluetooth Access Required',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'Georgia',
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'This app uses Bluetooth to connect to your OBD-II '
              'device and read live data from your car\'s engine. '
              'No personal data is collected.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF6678A8),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            // What is accessed
            _PermissionItem(
              icon: Icons.bluetooth_searching_rounded,
              text: 'Scan for nearby OBD-II Bluetooth devices',
            ),
            _PermissionItem(
              icon: Icons.cable_rounded,
              text: 'Connect to your OBD-II adapter',
            ),
            _PermissionItem(
              icon: Icons.speed_rounded,
              text: 'Read engine data (RPM, temperature, speed…)',
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF445A90),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  'Allow Bluetooth Access',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Georgia',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(
                'Not Now',
                style: TextStyle(color: Color(0xFF6678A8)),
              ),
            ),
          ],
        ),
      ),
    );
    return result ?? false;
  }

  void _showPermanentlyDeniedDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.bluetooth_disabled, color: Colors.redAccent),
            SizedBox(width: 8),
            Text('Permission Denied'),
          ],
        ),
        content: const Text(
          'Bluetooth permission was denied. To use OBD-II features, '
          'please enable Bluetooth permission for this app in your device settings.',
          style: TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF445A90),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  // ── Device scanning & connection ─────────────────────────────────────────────

  Future<void> _scanDevices() async {
    setState(() => _scanning = true);
    try {
      final devices = await _bt.getPairedDevices();
      if (!mounted) return;
      // Sort: OBD-likely devices first, others below.
      devices.sort((a, b) {
        final aObd = _isObdDevice(a) ? 0 : 1;
        final bObd = _isObdDevice(b) ? 0 : 1;
        return aObd.compareTo(bObd);
      });
      setState(() => _devices = devices);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Bluetooth error: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _connect(BluetoothDevice device) async {
    setState(() => _connecting = device);
    try {
      await _bt.connect(device);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Connected to ${device.name ?? device.address}'),
          backgroundColor: const Color(0xFF445A90),
        ),
      );
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      _showConnectionError(device.name ?? device.address);
    } finally {
      if (mounted) setState(() => _connecting = null);
    }
  }

  void _showConnectionError(String deviceName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.bluetooth_disabled, color: Colors.redAccent),
            SizedBox(width: 8),
            Text('Connection Failed'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Could not connect to "$deviceName".',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Text('Possible reasons:'),
            const SizedBox(height: 6),
            _ErrorReason(
              icon: Icons.device_unknown_outlined,
              text: 'This device is not an OBD-II adapter',
            ),
            _ErrorReason(
              icon: Icons.bluetooth_searching,
              text: 'OBD adapter is not powered on',
            ),
            _ErrorReason(
              icon: Icons.car_repair_outlined,
              text: 'Adapter is not plugged into the car',
            ),
            _ErrorReason(
              icon: Icons.link_off,
              text: 'Device already in use by another app',
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF445A90),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _disconnect() async {
    await _bt.disconnect();
    if (mounted) setState(() {});
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final connected = _bt.isConnected;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.obdConnection)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Status banner
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: connected
                  ? const Color(0xFFE8F5E9)
                  : const Color(0xFFFFF3CD),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: connected
                    ? const Color(0xFF43A047)
                    : const Color(0xFFFFB300),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  connected
                      ? Icons.bluetooth_connected
                      : Icons.bluetooth_disabled,
                  color: connected
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFFE65100),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    connected
                        ? AppStrings.obdConnected
                        : AppStrings.bluetoothNotConnected,
                    style: TextStyle(
                      color: connected
                          ? const Color(0xFF2E7D32)
                          : const Color(0xFF5D4037),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (connected) ...[
            AppPrimaryButton(
              label: AppStrings.disconnected,
              filled: false,
              onPressed: _disconnect,
            ),
          ] else ...[
            if (_scanning)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text(AppStrings.scanning),
                    ],
                  ),
                ),
              )
            else if (_devices.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text(AppStrings.noDevicesFound)),
              )
            else
              ...(_devices.map((device) {
                final isConnecting = _connecting == device;
                final isObd = _isObdDevice(device);
                return ListTile(
                  leading: Icon(
                    isObd ? Icons.car_repair_rounded : Icons.bluetooth,
                    color: isConnecting
                        ? const Color(0xFF445A90)
                        : isObd
                            ? const Color(0xFF445A90)
                            : Colors.grey,
                  ),
                  title: Text(device.name ?? device.address),
                  subtitle: Text(
                    isObd
                        ? device.address
                        : '${device.address}  •  Not an OBD device',
                    style: TextStyle(
                      color: isObd ? null : Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  trailing: isConnecting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: _connecting == null ? () => _connect(device) : null,
                );
              })),

            const SizedBox(height: 16),
            AppPrimaryButton(
              label: _scanning ? AppStrings.scanning : AppStrings.scanDevices,
              onPressed: _scanning ? () {} : _scanDevices,
            ),
          ],
        ],
      ),
    );
  }
}

// ── Helpers ──────────────────────────────────────────────────────────────────

enum _PermissionStatus { granted, notDetermined, permanentlyDenied }

/// Returns true if the device name looks like an OBD-II adapter.
bool _isObdDevice(BluetoothDevice d) {
  final name = (d.name ?? '').toLowerCase();
  const keywords = ['obd', 'elm', 'vlink', 'konnwei', 'veepeak', 'obdii', 'car'];
  return keywords.any(name.contains);
}

class _ErrorReason extends StatelessWidget {
  const _ErrorReason({required this.icon, required this.text});
  final IconData icon;
  final String   text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF6678A8)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

class _PermissionItem extends StatelessWidget {
  const _PermissionItem({required this.icon, required this.text});

  final IconData icon;
  final String   text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF445A90)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, color: Color(0xFF444444)),
            ),
          ),
        ],
      ),
    );
  }
}
