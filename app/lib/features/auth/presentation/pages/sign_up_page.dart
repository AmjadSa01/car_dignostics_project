import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/api_client.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey             = GlobalKey<FormState>();
  final _nameController      = TextEditingController();
  final _phoneController     = TextEditingController();
  final _emailController     = TextEditingController();
  final _passwordController  = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _loading = false;

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return AppStrings.passwordTooShort;
    if (!value.contains(RegExp(r'[A-Z]'))) return AppStrings.passwordNeedsUppercase;
    if (!value.contains(RegExp(r'[a-z]'))) return AppStrings.passwordNeedsLowercase;
    if (!value.contains(RegExp(r'[0-9]'))) return AppStrings.passwordNeedsNumber;
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value != _passwordController.text) return AppStrings.passwordsDoNotMatch;
    return null;
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.register(
        fullName: _nameController.text.trim(),
        email:    _emailController.text.trim(),
        password: _passwordController.text,
        phone:    _phoneController.text.trim().isEmpty
                    ? null
                    : _phoneController.text.trim(),
      );
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/dashboard');
    } on ApiException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.redAccent),
      );
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Connection error. Check server address.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: const Color(0xFFECE8EA),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: -95,
                left: -65,
                child: Container(
                  width: 260,
                  height: 210,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF7F8FA),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                top: -35,
                right: -38,
                child: Container(
                  width: 165,
                  height: 165,
                  decoration: const BoxDecoration(
                    color: Color(0xFFA9B2C8),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                top: 34,
                right: -38,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: const BoxDecoration(
                    color: Color(0xFFD2D7E4),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  height: 190,
                  decoration: const BoxDecoration(
                    color: Color(0xFF8F9DC6),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(220),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 44),
                      _InputPill(hint: AppStrings.fullName, controller: _nameController),
                      const SizedBox(height: 12),
                      _InputPill(hint: AppStrings.phoneNumber, controller: _phoneController),
                      const SizedBox(height: 12),
                      _InputPill(hint: AppStrings.email, controller: _emailController),
                      const SizedBox(height: 12),
                      _PasswordPill(
                        hint: AppStrings.password,
                        controller: _passwordController,
                        validator: _validatePassword,
                      ),
                      const SizedBox(height: 4),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: Text(
                            AppStrings.passwordRequirements,
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF6678A8),
                              fontFamily: 'Georgia',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _PasswordPill(
                        hint: AppStrings.confirmPassword,
                        controller: _confirmPasswordController,
                        validator: _validateConfirmPassword,
                      ),
                      const Spacer(),
                      _PrimaryCta(
                        label: AppStrings.signUp,
                        loading: _loading,
                        onTap: _register,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        AppStrings.haveAccount,
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFFE7DFDB),
                          fontFamily: 'Georgia',
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SecondaryCta(
                        label: AppStrings.signIn,
                        onTap: () => Navigator.pushNamed(context, '/sign-in'),
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InputPill extends StatelessWidget {
  const _InputPill({required this.hint, required this.controller});

  final String hint;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontFamily: 'Georgia',
        color: Color(0xFFAA8F95),
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'Georgia',
          color: Color(0xFFAA8F95),
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        filled: true,
        fillColor: const Color(0xFFF4F5F7),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFAAB3CB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFAAB3CB)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }
}

class _PasswordPill extends StatelessWidget {
  const _PasswordPill({
    required this.hint,
    required this.controller,
    required this.validator,
  });

  final String hint;
  final TextEditingController controller;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: true,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontFamily: 'Georgia',
        color: Color(0xFFAA8F95),
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'Georgia',
          color: Color(0xFFAA8F95),
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        filled: true,
        fillColor: const Color(0xFFF4F5F7),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFAAB3CB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFAAB3CB)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }
}

class _PrimaryCta extends StatelessWidget {
  const _PrimaryCta({
    required this.label,
    required this.onTap,
    this.loading = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF6678A8),
        borderRadius: BorderRadius.circular(22),
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF7F8FA),
          foregroundColor: const Color(0xFF445A90),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        onPressed: loading ? null : onTap,
        child: loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}

class _SecondaryCta extends StatelessWidget {
  const _SecondaryCta({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        onPressed: onTap,
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: 'Georgia',
            fontSize: 32,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
