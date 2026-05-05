import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/theme/app_design_tokens.dart';

class AlertDetailPage extends StatelessWidget {
  const AlertDetailPage({super.key});

  // ── Helpers ────────────────────────────────────────────────────────────────

  Color _severityColor(String severity) {
    switch (severity) {
      case 'critical': return Colors.red;
      case 'high':     return Colors.orange;
      case 'medium':   return Colors.amber;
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
              '$label Severity Alert',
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
    final alert    = ModalRoute.of(context)?.settings.arguments
        as Map<String, dynamic>? ?? {};

    final title      = alert['title']      as String? ?? 'Alert';
    final message    = alert['message']    as String? ?? '';
    final severity   = alert['severity']   as String? ?? 'low';
    final alertType  = alert['alert_type'] as String? ?? '';
    final raisedAt   = alert['raised_at']  as String? ?? '';
    final isRead     = alert['is_read']    as bool?   ?? false;
    final ackAt      = alert['acknowledged_at'] as String?;

    final color = _severityColor(severity);

    String _fmtDate(String? raw) {
      if (raw == null || raw.isEmpty) return '—';
      return raw.replaceFirst('T', ' ').split('.').first;
    }

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.alertDetails)),
      backgroundColor: AppColors.bgBottom,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          _statusBadge(severity),
          const SizedBox(height: AppSpacing.md),

          _infoCard(
            title: title,
            children: [
              _row('Message', message.isNotEmpty ? message : '—'),
              if (alertType.isNotEmpty) ...[
                const Divider(height: AppSpacing.lg),
                _row(
                  'Alert Type',
                  alertType.replaceAll('_', ' '),
                  valueColor: color,
                ),
              ],
              const Divider(height: AppSpacing.lg),
              _row(
                'Severity',
                severity[0].toUpperCase() + severity.substring(1),
                valueColor: color,
              ),
              const Divider(height: AppSpacing.lg),
              _row('Status', isRead ? 'Read' : 'Unread',
                  valueColor: isRead ? AppColors.success : Colors.orange),
              const Divider(height: AppSpacing.lg),
              _row('Raised at', _fmtDate(raisedAt)),
              if (ackAt != null && ackAt.isNotEmpty) ...[
                const Divider(height: AppSpacing.lg),
                _row('Acknowledged at', _fmtDate(ackAt)),
              ],
            ],
          ),

          // Warning box for critical/high alerts
          if (severity == 'critical' || severity == 'high') ...[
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
                  Icon(Icons.warning_amber_rounded, color: color),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      severity == 'critical'
                          ? 'Critical issue detected. Stop driving and visit a mechanic immediately.'
                          : 'Important issue detected. Please visit a mechanic soon.',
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
