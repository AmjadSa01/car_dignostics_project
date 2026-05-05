import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/diagnosis_service.dart';
import '../../../../core/services/api_client.dart';
import '../../../../core/theme/app_design_tokens.dart';

/// Displays the AI diagnosis result.
///
/// Accepts route arguments as [Map<String, dynamic>?] — the raw AI response:
///   { "status": "ready", "diagnosis": "...", "confidence": 0.87,
///     "alert_required": true, "alert_type": "O2_SENSOR_SLOW_RESPONSE" }
///
/// If no arguments are passed, the page falls back to fetching the latest
/// saved diagnosis from the Laravel backend.
class DiagnosisResultPage extends StatefulWidget {
  const DiagnosisResultPage({super.key});

  @override
  State<DiagnosisResultPage> createState() => _DiagnosisResultPageState();
}

class _DiagnosisResultPageState extends State<DiagnosisResultPage> {
  Map<String, dynamic>? _aiResult;   // from route args (live AI response)
  List<Map<String, dynamic>> _saved = []; // from Laravel backend
  bool _loading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      _aiResult = args;
    } else {
      _loadSaved();
    }
  }

  Future<void> _loadSaved() async {
    setState(() => _loading = true);
    try {
      final data = await DiagnosisService.getDiagnoses();
      setState(() => _saved = data.cast<Map<String, dynamic>>());
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Failed to load diagnoses');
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

  // ── Helpers ────────────────────────────────────────────────────────────────

  Color _confidenceColor(double c) {
    if (c >= 0.8) return AppColors.danger;
    if (c >= 0.5) return Colors.orange;
    return Colors.amber;
  }

  Color _alertColor(bool alert) => alert ? AppColors.danger : AppColors.success;

  // ── Live AI result (passed as route args) ─────────────────────────────────

  Widget _liveResult(Map<String, dynamic> r) {
    final diagnosis    = r['diagnosis']      as String? ?? 'No diagnosis';
    final confidence   = (r['confidence']    as num?)?.toDouble() ?? 0.0;
    final alertReq     = r['alert_required'] as bool?  ?? false;
    final alertType    = r['alert_type']     as String? ?? '';
    final collected    = r['readings_collected'] as int? ?? 0;
    final explanation  = r['explanation']    as String? ?? '';

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        _statusBadge(alertReq),
        const SizedBox(height: AppSpacing.md),
        _infoCard(
          title: 'AI Diagnosis',
          children: [
            _row('Result', diagnosis),
            const Divider(height: AppSpacing.lg),
            _row('Readings collected', '$collected'),
            const Divider(height: AppSpacing.lg),
            _row(
              'Confidence',
              '${(confidence * 100).toStringAsFixed(1)} %',
              valueColor: _confidenceColor(confidence),
            ),
            if (alertReq) ...[
              const Divider(height: AppSpacing.lg),
              _row(
                'Alert type',
                alertType.replaceAll('_', ' '),
                valueColor: AppColors.danger,
              ),
            ],
            if (explanation.isNotEmpty) ...[
              const Divider(height: AppSpacing.lg),
              Text('Why', style: AppTextStyles.bodyMuted),
              const SizedBox(height: AppSpacing.xs),
              Text(explanation, style: AppTextStyles.body),
            ],
          ],
        ),
        if (alertReq) ...[
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.08),
              borderRadius: AppRadius.card,
              border: Border.all(color: AppColors.danger.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: AppColors.danger),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'A serious malfunction was detected. Please visit a mechanic.',
                    style: AppTextStyles.body.copyWith(color: AppColors.danger),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // ── Saved diagnoses from Laravel backend ──────────────────────────────────

  Widget _savedList() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_saved.isEmpty) {
      return const Center(child: Text('No diagnoses found'));
    }
    return RefreshIndicator(
      onRefresh: _loadSaved,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: _saved.length,
        itemBuilder: (_, i) {
          final d          = _saved[i];
          final diagnosis  = d['diagnosis']   as String? ?? '';
          final confidence = (d['confidence'] as num?)?.toDouble() ?? 0.0;
          final alertReq   = d['alert_required'] as bool? ?? false;
          final createdAt  = d['created_at']  as String? ?? '';

          return Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        alertReq
                            ? Icons.warning_amber_rounded
                            : Icons.check_circle_outline,
                        color: _alertColor(alertReq),
                        size: 18,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          diagnosis,
                          style: AppTextStyles.body
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Confidence: ${(confidence * 100).toStringAsFixed(1)} %',
                    style: AppTextStyles.bodyMuted.copyWith(
                      color: _confidenceColor(confidence),
                    ),
                  ),
                  if (createdAt.isNotEmpty)
                    Text(
                      createdAt.replaceFirst('T', ' ').split('.').first,
                      style: AppTextStyles.bodyMuted,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Reusable widgets ──────────────────────────────────────────────────────

  Widget _statusBadge(bool alert) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: _alertColor(alert).withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _alertColor(alert)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              alert ? Icons.warning_amber_rounded : Icons.check_circle_outline,
              color: _alertColor(alert),
              size: 18,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              alert ? 'Alert Required' : 'Diagnosis Complete',
              style: TextStyle(
                color: _alertColor(alert),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({required String title, required List<Widget> children}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.heading),
            const SizedBox(height: AppSpacing.sm),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.bodyMuted),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.diagnosisResult)),
      body: _aiResult != null ? _liveResult(_aiResult!) : _savedList(),
    );
  }
}
