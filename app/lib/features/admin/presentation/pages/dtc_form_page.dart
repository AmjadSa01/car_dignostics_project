import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/admin_service.dart';
import '../../../../core/services/api_client.dart';
import '../../../../core/theme/app_design_tokens.dart';

class DtcFormPage extends StatefulWidget {
  const DtcFormPage({super.key, required this.isEdit, this.dtc});

  final bool isEdit;
  final Map<String, dynamic>? dtc;

  @override
  State<DtcFormPage> createState() => _DtcFormPageState();
}

class _DtcFormPageState extends State<DtcFormPage> {
  final _formKey               = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _actionController;
  String _severity = 'low';
  bool _loading = false;

  static const _severities = ['low', 'medium', 'high', 'critical'];

  @override
  void initState() {
    super.initState();
    final d = widget.dtc;
    _codeController   = TextEditingController(text: d?['code']                        as String? ?? '');
    _titleController  = TextEditingController(text: d?['default_title']               as String? ?? '');
    _descController   = TextEditingController(text: d?['default_description']         as String? ?? '');
    _actionController = TextEditingController(text: d?['default_recommended_action']  as String? ?? '');
    _severity = d?['default_severity'] as String? ?? 'low';
  }

  @override
  void dispose() {
    _codeController.dispose();
    _titleController.dispose();
    _descController.dispose();
    _actionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      if (widget.isEdit) {
        await AdminService.updateDtcCode(
          widget.dtc!['id'] as int,
          defaultTitle:             _titleController.text.trim(),
          defaultDescription:       _descController.text.trim(),
          defaultSeverity:          _severity,
          defaultRecommendedAction: _actionController.text.trim().isEmpty
                                      ? null
                                      : _actionController.text.trim(),
        );
      } else {
        await AdminService.createDtcCode(
          code:                    _codeController.text.trim().toUpperCase(),
          defaultTitle:            _titleController.text.trim(),
          defaultDescription:      _descController.text.trim(),
          defaultSeverity:         _severity,
          defaultRecommendedAction: _actionController.text.trim().isEmpty
                                      ? null
                                      : _actionController.text.trim(),
        );
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Connection error. Please try again.');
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
      appBar: AppBar(
        title: Text(widget.isEdit ? AppStrings.editDtcCode : AppStrings.addDtcCode),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            if (!widget.isEdit)
              _field(
                controller: _codeController,
                hint: AppStrings.dtcCodeHint,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'DTC code is required' : null,
              ),
            if (!widget.isEdit) const SizedBox(height: AppSpacing.sm),
            _field(
              controller: _titleController,
              hint: AppStrings.defaultTitle,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            _field(
              controller: _descController,
              hint: AppStrings.defaultDescription,
              maxLines: 3,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Description is required' : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            _field(
              controller: _actionController,
              hint: AppStrings.recommendedActionOptional,
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String>(
              // ignore: deprecated_member_use
              value: _severity,
              decoration: InputDecoration(
                labelText: AppStrings.severity,
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                border: OutlineInputBorder(
                  borderRadius: AppRadius.input,
                  borderSide: const BorderSide(color: AppColors.stroke),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppRadius.input,
                  borderSide: const BorderSide(color: AppColors.stroke),
                ),
              ),
              items: _severities
                  .map(
                    (s) => DropdownMenuItem(
                      value: s,
                      child: Text(s[0].toUpperCase() + s.substring(1)),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _severity = v ?? 'low'),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.buttonPill,
                  ),
                ),
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        widget.isEdit ? AppStrings.editDtcCode : AppStrings.addDtcCode,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    bool obscureText = false,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: const BorderSide(color: AppColors.stroke),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: const BorderSide(color: AppColors.stroke),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: const BorderSide(color: AppColors.danger),
        ),
      ),
    );
  }
}
