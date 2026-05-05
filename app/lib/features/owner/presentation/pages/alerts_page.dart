import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/alert_service.dart';
import '../../../../core/services/api_client.dart';

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  List<Map<String, dynamic>> _alerts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    setState(() => _loading = true);
    try {
      final data = await AlertService.getAlerts();
      setState(() => _alerts = data.cast<Map<String, dynamic>>());
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Failed to load alerts');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _markAllRead() async {
    try {
      await AlertService.markAllRead();
      _loadAlerts();
    } catch (_) {}
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
  }

  IconData _icon(String severity) {
    switch (severity) {
      case 'critical': return Icons.notification_important;
      case 'high':     return Icons.warning_amber;
      default:         return Icons.info_outline;
    }
  }

  Color _color(String severity) {
    switch (severity) {
      case 'critical': return Colors.red;
      case 'high':     return Colors.orange;
      case 'medium':   return Colors.amber;
      default:         return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.alerts),
        actions: [
          if (_alerts.any((a) => a['is_read'] == false))
            TextButton(
              onPressed: _markAllRead,
              child: const Text(
                'Mark all read',
                style: TextStyle(color: Color(0xFF445A90)),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _alerts.isEmpty
              ? const Center(child: Text('No alerts'))
              : RefreshIndicator(
                  onRefresh: _loadAlerts,
                  child: ListView.builder(
                    itemCount: _alerts.length,
                    itemBuilder: (context, index) {
                      final alert    = _alerts[index];
                      final severity = alert['severity'] as String? ?? 'low';
                      final isRead   = alert['is_read']  as bool?   ?? true;
                      return ListTile(
                        leading: Icon(_icon(severity), color: _color(severity)),
                        title: Text(
                          alert['title'] as String? ?? '',
                          style: TextStyle(
                            fontWeight: isRead
                                ? FontWeight.normal
                                : FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          alert['message'] as String? ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          if (!isRead) {
                            AlertService.markRead(alert['id'] as int);
                            setState(() => alert['is_read'] = true);
                          }
                          Navigator.pushNamed(
                            context,
                            '/owner/alert-detail',
                            arguments: alert,
                          );
                        },
                      );
                    },
                  ),
                ),
    );
  }
}
