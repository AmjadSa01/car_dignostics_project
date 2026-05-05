import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/auth_service.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _sent = false;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.forgotPassword(_emailController.text.trim());
      if (!mounted) return;
      setState(() => _sent = true);
    } catch (_) {
      // Show success anyway — do not leak whether the email exists
      if (!mounted) return;
      setState(() => _sent = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_ios,
                            color: Color(0xFF445A90)),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        AppStrings.forgotPasswordTitle,
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF445A90),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        AppStrings.enterEmailToReset,
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 14,
                          color: Color(0xFF6678A8),
                        ),
                      ),
                      const SizedBox(height: 32),
                      if (_sent)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDFF0D8),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF3C763D)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.check_circle,
                                  color: Color(0xFF3C763D)),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  AppStrings.resetLinkSent,
                                  style: TextStyle(
                                    fontFamily: 'Georgia',
                                    color: Color(0xFF3C763D),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else ...[
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            color: Color(0xFFAA8F95),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your email';
                            }
                            if (!value.contains('@')) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            hintText: AppStrings.email,
                            hintStyle: const TextStyle(
                              fontFamily: 'Georgia',
                              color: Color(0xFFAA8F95),
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF4F5F7),
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide:
                                  const BorderSide(color: Color(0xFFAAB3CB)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide:
                                  const BorderSide(color: Color(0xFFAAB3CB)),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide:
                                  const BorderSide(color: Colors.redAccent),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Container(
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
                            onPressed: _loading ? null : _submit,
                            child: _loading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : const Text(
                              AppStrings.resetPassword,
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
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
