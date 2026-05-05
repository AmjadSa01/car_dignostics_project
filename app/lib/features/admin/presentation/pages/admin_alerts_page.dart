import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/admin_service.dart';
import '../../../../core/services/api_client.dart';

class AdminAlertsPage extends StatefulWidget {
  const AdminAlertsPage({super.key});

  @override
  State<AdminAlertsPage> createState() => _AdminAlertsPageState();
}

class _AdminAlertsPageState extends State<AdminAlertsPage> {
  List<Map<String, dynamic>> _alerts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await AdminService.getAlerts();
      setState(() => _alerts = data.cast<Map<String, dynamic>>());
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Failed to load alerts');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
  }

  Color _color(String s) {
    switch (s) {
      case 'critical': return Colors.red;
      case 'high':     return Colors.orange;
      case 'medium':   return Colors.amber;
      default:         return Colors.blueGrey;
    }
  }

  IconData _icon(String s) {
    switch (s) {
      case 'critical': return Icons.notification_important;
      case 'high':     return Icons.warning_amber;
      default:         return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.alerts)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _alerts.isEmpty
              ? const Center(child: Text('No alerts'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    itemCount: _alerts.length,
                    itemBuilder: (context, index) {
                      final a        = _alerts[index];
                      final severity = a['severity'] as String? ?? 'low';
                      final user     = a['user'] as Map<String, dynamic>?;
                      final vehicle  = a['vehicle'] as Map<String, dynamic>?;
                      final subtitle = [
                        if (user != null) 'User: ${user['email']}',
                        if (vehicle != null)
                          'Vehicle: ${vehicle['make']} ${vehicle['model']}',
                      ].join(' | ');

                      return ListTile(
                        leading: Icon(_icon(severity), color: _color(severity)),
                        title: Text(a['title'] as String? ?? ''),
                        subtitle: Text(subtitle.isNotEmpty ? subtitle : ''),
                      );
                    },
                  ),
                ),
    );
  }
}
