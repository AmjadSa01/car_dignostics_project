import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/admin_service.dart';
import '../../../../core/services/api_client.dart';
import '../../../../core/theme/app_design_tokens.dart';

class DtcManagementPage extends StatefulWidget {
  const DtcManagementPage({super.key});

  @override
  State<DtcManagementPage> createState() => _DtcManagementPageState();
}

class _DtcManagementPageState extends State<DtcManagementPage> {
  List<Map<String, dynamic>> _codes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await AdminService.getDtcCodes();
      setState(() => _codes = data.cast<Map<String, dynamic>>());
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Failed to load DTC codes');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _confirmDelete(int index) async {
    final dtc = _codes[index];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.deleteDtcCode),
        content: Text(
          '${AppStrings.confirmDeleteDtc}\n\n${dtc['code']} — ${dtc['default_title']}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text(AppStrings.yesDelete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    try {
      await AdminService.deleteDtcCode(dtc['id'] as int);
      setState(() => _codes.removeAt(index));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('DTC code deleted'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } on ApiException catch (e) {
      _showError(e.message);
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
      appBar: AppBar(
        title: const Text(AppStrings.dtcManagement),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              await Navigator.pushNamed(context, '/admin/dtc/create');
              _load();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _codes.isEmpty
              ? const Center(child: Text('No DTC codes found'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    itemCount: _codes.length,
                    itemBuilder: (context, index) {
                      final dtc      = _codes[index];
                      final severity = dtc['default_severity'] as String? ?? 'low';
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              _severityColor(severity).withValues(alpha: 0.15),
                          child: Text(
                            (dtc['code'] as String? ?? '').length > 4
                                ? (dtc['code'] as String).substring(0, 4)
                                : dtc['code'] as String? ?? '',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: _severityColor(severity),
                            ),
                          ),
                        ),
                        title: Text(dtc['code'] as String? ?? ''),
                        subtitle: Text(dtc['default_title'] as String? ?? ''),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _severityColor(severity)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                severity.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: _severityColor(severity),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: AppColors.primaryDark,
                              ),
                              onPressed: () async {
                                await Navigator.pushNamed(
                                  context,
                                  '/admin/dtc/edit',
                                  arguments: dtc,
                                );
                                _load();
                              },
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.redAccent,
                              ),
                              onPressed: () => _confirmDelete(index),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
