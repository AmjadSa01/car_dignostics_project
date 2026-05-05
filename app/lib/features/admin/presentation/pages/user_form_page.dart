import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/admin_service.dart';
import '../../../../core/services/api_client.dart';
import '../../../../core/theme/app_design_tokens.dart';

class UserFormPage extends StatefulWidget {
  const UserFormPage({super.key, required this.isEdit, this.user});

  final bool isEdit;
  final Map<String, dynamic>? user;

  @override
  State<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final _formKey            = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  final _passwordController = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final u      = widget.user;
    _nameController  = TextEditingController(text: u?['full_name'] as String? ?? '');
    _emailController = TextEditingController(text: u?['email']     as String? ?? '');
    _phoneController = TextEditingController(text: u?['phone']     as String? ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value) {
    if (!widget.isEdit && (value == null || value.isEmpty)) {
      return 'Password is required';
    }
    if (value != null && value.isNotEmpty) {
      if (value.length < 8) return AppStrings.passwordTooShort;
      if (!value.contains(RegExp(r'[A-Z]'))) return AppStrings.passwordNeedsUppercase;
      if (!value.contains(RegExp(r'[a-z]'))) return AppStrings.passwordNeedsLowercase;
      if (!value.contains(RegExp(r'[0-9]')))  return AppStrings.passwordNeedsNumber;
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      if (widget.isEdit) {
        await AdminService.updateUser(
          widget.user!['id'] as int,
          fullName: _nameController.text.trim(),
          email:    _emailController.text.trim(),
          phone:    _phoneController.text.trim().isEmpty
                      ? null
                      : _phoneController.text.trim(),
        );
      } else {
        await AdminService.createUser(
          fullName: _nameController.text.trim(),
          email:    _emailController.text.trim(),
          password: _passwordController.text,
          phone:    _phoneController.text.trim().isEmpty
                      ? null
                      : _phoneController.text.trim(),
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
        title: Text(widget.isEdit ? AppStrings.updateUser : AppStrings.addUser),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            _field(
              controller: _nameController,
              hint: AppStrings.fullName,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Full name is required' : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            _field(
              controller: _emailController,
              hint: AppStrings.email,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Email is required';
                if (!v.contains('@')) return 'Enter a valid email';
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _field(
              controller: _phoneController,
              hint: AppStrings.phoneNumber,
              keyboardType: TextInputType.phone,
            ),
            if (!widget.isEdit) ...[
              const SizedBox(height: AppSpacing.sm),
              _field(
                controller: _passwordController,
                hint: AppStrings.password,
                obscureText: true,
                validator: _validatePassword,
              ),
              const SizedBox(height: 4),
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Text(
                  AppStrings.passwordRequirements,
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ),
            ],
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
                        widget.isEdit ? AppStrings.updateUser : AppStrings.addUser,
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
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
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
