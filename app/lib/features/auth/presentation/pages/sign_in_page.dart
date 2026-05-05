import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/api_client.dart';
import 'forgot_password_page.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _signIn() async {
    if (_emailCtrl.text.trim().isEmpty || _passwordCtrl.text.isEmpty) {
      _showError('Please fill in all fields');
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await AuthService.login(
        email:    _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
      final role = (res['user'] as Map<String, dynamic>)['role'] as String?;
      if (!mounted) return;
      if (role == 'admin') {
        Navigator.pushReplacementNamed(context, '/admin/dashboard');
      } else {
        Navigator.pushReplacementNamed(context, '/dashboard');
      }
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Connection error. Check server address.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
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
                child: Column(
                  children: [
                    const Spacer(flex: 8),
                    _InputPill(hint: AppStrings.email, controller: _emailCtrl),
                    const SizedBox(height: 14),
                    _InputPill(
                      hint: AppStrings.password,
                      obscureText: true,
                      controller: _passwordCtrl,
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ForgotPasswordPage(),
                          ),
                        ),
                        child: const Text(
                          AppStrings.forgotPassword,
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 13,
                            color: Color(0xFF445A90),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(flex: 9),
                    _PrimaryCta(
                      label: AppStrings.signIn,
                      loading: _loading,
                      onTap: _signIn,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      AppStrings.dontHaveAccount,
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFFE7DFDB),
                        fontFamily: 'Georgia',
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SecondaryCta(
                      label: AppStrings.signUp,
                      onTap: () => Navigator.pushNamed(context, '/sign-up'),
                    ),
                    const SizedBox(height: 14),
                  ],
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
  const _InputPill({
    required this.hint,
    this.obscureText = false,
    required this.controller,
  });

  final String hint;
  final bool obscureText;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontFamily: 'Georgia',
        color: Color(0xFFAA8F95),
        fontSize: 17,
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'Georgia',
          color: Color(0xFFAA8F95),
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
        filled: true,
        fillColor: const Color(0xFFF4F5F7),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFAAB3CB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFAAB3CB)),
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
