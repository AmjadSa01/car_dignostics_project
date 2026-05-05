import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/api_client.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../shared/widgets/app_controls.dart';

class AdminSignInPage extends StatefulWidget {
  const AdminSignInPage({super.key});

  @override
  State<AdminSignInPage> createState() => _AdminSignInPageState();
}

class _AdminSignInPageState extends State<AdminSignInPage> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_emailCtrl.text.trim().isEmpty || _passwordCtrl.text.isEmpty) {
      _showError('Please fill in all fields');
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await AuthService.login(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
      final role = (res['user'] as Map<String, dynamic>?)?['role'] as String?;
      if (role != 'admin') {
        await AuthService.logout();
        if (!mounted) return;
        _showError('This account is not an admin account');
        return;
      }
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/admin/dashboard');
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Connection error. Check server address.');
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
      appBar: AppBar(title: const Text(AppStrings.adminSignIn)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            AppInputField(
              hint: AppStrings.email,
              controller: _emailCtrl,
              enabled: !_loading,
            ),
            const SizedBox(height: 12),
            AppInputField(
              hint: AppStrings.password,
              obscureText: true,
              controller: _passwordCtrl,
              enabled: !_loading,
            ),
            const SizedBox(height: 20),
            _loading
                ? const Center(child: CircularProgressIndicator())
                : AppPrimaryButton(
                    label: AppStrings.signIn,
                    onPressed: _signIn,
                  ),
          ],
        ),
      ),
    );
  }
}
