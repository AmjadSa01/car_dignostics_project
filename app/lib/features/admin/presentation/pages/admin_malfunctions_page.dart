import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/admin_service.dart';
import '../../../../core/services/api_client.dart';

class AdminMalfunctionsPage extends StatefulWidget {
  const AdminMalfunctionsPage({super.key});

  @override
  State<AdminMalfunctionsPage> createState() => _AdminMalfunctionsPageState();
}

class _AdminMalfunctionsPageState extends State<AdminMalfunctionsPage> {
  List<Map<String, dynamic>> _malfunctions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await AdminService.getMalfunctions();
      setState(() => _malfunctions = data.cast<Map<String, dynamic>>());
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Failed to load malfunctions');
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

  Color _severityColor(String s) {
    switch (s) {
      case 'critical': return Colors.red;
      case 'high':     return Colors.orange;
      case 'medium':   return Colors.amber;
      default:         return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.displayMalfunctions)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _malfunctions.isEmpty
              ? const Center(child: Text('No malfunctions'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    itemCount: _malfunctions.length,
                    itemBuilder: (context, index) {
                      final m        = _malfunctions[index];
                      final severity = m['severity'] as String? ?? 'low';
                      final vehicle  = m['vehicle'] as Map<String, dynamic>?;
                      final status   = m['status'] as String? ?? '';
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              _severityColor(severity).withValues(alpha: 0.15),
                          child: Icon(
                            Icons.car_repair,
                            color: _severityColor(severity),
                            size: 20,
                          ),
                        ),
                        title: Text(
                          '${m['title']} - ${severity.toUpperCase()}',
                        ),
                        subtitle: Text(
                          vehicle != null
                              ? 'Vehicle: ${vehicle['make']} ${vehicle['model']} | Status: ${status.toUpperCase()}'
                              : 'Status: ${status.toUpperCase()}',
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
