import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/auth_service.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  bool _loggingOut = false;

  Future<void> _logout() async {
    setState(() => _loggingOut = true);
    try {
      await AuthService.logout();
    } catch (_) {
      // token cleared locally even if server call fails
    }
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final items = <({String title, IconData icon, String route})>[
      (
        title: AppStrings.userManagement,
        icon: Icons.people_alt_outlined,
        route: '/admin/users',
      ),
      (
        title: AppStrings.manageData,
        icon: Icons.storage_outlined,
        route: '/admin/data',
      ),
      (
        title: AppStrings.alerts,
        icon: Icons.notifications_active_outlined,
        route: '/admin/alerts',
      ),
      (
        title: AppStrings.displayMalfunctions,
        icon: Icons.car_repair_outlined,
        route: '/admin/malfunctions',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.adminDashboard),
        actions: [
          _loggingOut
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout),
                ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          return Card(
            child: InkWell(
              onTap: () => Navigator.pushNamed(context, item.route),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item.icon, size: 40),
                  const SizedBox(height: 8),
                  Text(item.title, textAlign: TextAlign.center),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
