import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/profile_service.dart';
import '../../../../core/services/api_client.dart';
import '../../../../shared/widgets/app_controls.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _nameCtrl  = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _loading = false;
  bool _saving  = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final data = await ProfileService.getProfile();
      _nameCtrl.text  = data['full_name']  as String? ?? '';
      _phoneCtrl.text = data['phone']      as String? ?? '';
      _emailCtrl.text = data['email']      as String? ?? '';
    } catch (_) {
      // ignore if offline
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveChanges() async {
    setState(() => _saving = true);
    try {
      await ProfileService.updateProfile(
        fullName: _nameCtrl.text.trim(),
        phone:    _phoneCtrl.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated')),
      );
    } on ApiException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.ownerProfile)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                AppInputField(
                  hint: AppStrings.fullName,
                  controller: _nameCtrl,
                ),
                const SizedBox(height: 12),
                AppInputField(
                  hint: AppStrings.phoneNumber,
                  controller: _phoneCtrl,
                ),
                const SizedBox(height: 12),
                AppInputField(
                  hint: AppStrings.email,
                  controller: _emailCtrl,
                  enabled: false,
                ),
                const SizedBox(height: 20),
                AppPrimaryButton(
                  label: _saving ? 'Saving...' : AppStrings.saveChanges,
                  onPressed: _saving ? () {} : _saveChanges,
                ),
                const SizedBox(height: 12),
                AppPrimaryButton(
                  label: AppStrings.logout,
                  filled: false,
                  onPressed: _logout,
                ),
                const SizedBox(height: 12),
                AppPrimaryButton(
                  label: AppStrings.deleteAccount,
                  filled: false,
                  onPressed: () =>
                      Navigator.pushNamed(context, '/owner/delete-account'),
                ),
              ],
            ),
    );
  }
}
