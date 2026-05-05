import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/dtc_service.dart';
import '../../../../core/services/api_client.dart';

class DtcCodesPage extends StatefulWidget {
  const DtcCodesPage({super.key});

  @override
  State<DtcCodesPage> createState() => _DtcCodesPageState();
}

class _DtcCodesPageState extends State<DtcCodesPage> {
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
      final data = await DtcService.getDtcCodes();
      setState(() => _codes = data.cast<Map<String, dynamic>>());
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Failed to load DTC codes');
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.dtcCodes)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _codes.isEmpty
              ? const Center(child: Text('No DTC codes found'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    itemCount: _codes.length,
                    itemBuilder: (context, index) {
                      final c        = _codes[index];
                      final severity = c['severity'] as String? ?? 'low';
                      return ListTile(
                        title: Text('${c['code']} - ${c['title']}'),
                        subtitle: Text('Severity: ${severity.toUpperCase()}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pushNamed(
                          context,
                          '/owner/dtc-detail',
                          arguments: c,
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
