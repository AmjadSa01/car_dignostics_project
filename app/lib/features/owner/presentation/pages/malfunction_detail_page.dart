import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/theme/app_design_tokens.dart';

class MalfunctionDetailPage extends StatelessWidget {
  const MalfunctionDetailPage({super.key});

  // ── Helpers ────────────────────────────────────────────────────────────────

  Color _severityColor(String severity) {
    switch (severity) {
      case 'critical': return Colors.red;
      case 'high':     return Colors.orange;
      case 'medium':   return Colors.amber;
      default:         return Colors.blueGrey;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'active':   return Colors.red;
      case 'resolved': return AppColors.success;
      case 'ignored':  return Colors.blueGrey;
      default:         return Colors.blueGrey;
    }
  }

  IconData _severityIcon(String severity) {
    switch (severity) {
      case 'critical': return Icons.notification_important_rounded;
      case 'high':     return Icons.warning_amber_rounded;
      case 'medium':   return Icons.info_rounded;
      default:         return Icons.check_circle_outline;
    }
  }

  String _fmtDate(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    return raw.replaceFirst('T', ' ').split('.').first;
  }

  // ── Widgets ────────────────────────────────────────────────────────────────

  Widget _statusBadge(String severity) {
    final color = _severityColor(severity);
    final icon  = _severityIcon(severity);
    final label = severity[0].toUpperCase() + severity.substring(1);

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: AppSpacing.xs),
            Text(
              '$label Severity',
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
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

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final m = ModalRoute.of(context)?.settings.arguments
        as Map<String, dynamic>? ?? {};

    final title       = m['title']       as String? ?? 'Malfunction';
    final description = m['description'] as String? ?? '';
    final severity    = m['severity']    as String? ?? 'low';
    final status      = m['status']      as String? ?? 'active';
    final detectedAt  = m['detected_at'] as String?;
    final resolvedAt  = m['resolved_at'] as String?;

    final color = _severityColor(severity);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.malfunctionDetails)),
      backgroundColor: AppColors.bgBottom,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          _statusBadge(severity),
          const SizedBox(height: AppSpacing.md),

          _infoCard(
            title: title,
            children: [
              if (description.isNotEmpty) ...[
                _row('Description', description),
                const Divider(height: AppSpacing.lg),
              ],
              _row(
                'Severity',
                severity[0].toUpperCase() + severity.substring(1),
                valueColor: color,
              ),
              const Divider(height: AppSpacing.lg),
              _row(
                'Status',
                status[0].toUpperCase() + status.substring(1),
                valueColor: _statusColor(status),
              ),
              const Divider(height: AppSpacing.lg),
              _row('Detected at', _fmtDate(detectedAt)),
              if (resolvedAt != null && resolvedAt.isNotEmpty) ...[
                const Divider(height: AppSpacing.lg),
                _row('Resolved at', _fmtDate(resolvedAt),
                    valueColor: AppColors.success),
              ],
            ],
          ),

          // Warning box for active critical/high malfunctions
          if (status == 'active' &&
              (severity == 'critical' || severity == 'high')) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                borderRadius: AppRadius.card,
                border: Border.all(color: color.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  Icon(Icons.build_circle_outlined, color: color),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      severity == 'critical'
                          ? 'Critical malfunction — stop driving and visit a mechanic immediately.'
                          : 'Significant malfunction detected — please visit a mechanic soon.',
                      style: AppTextStyles.body.copyWith(color: color),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
