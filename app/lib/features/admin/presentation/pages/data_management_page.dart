import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';

class DataManagementPage extends StatelessWidget {
  const DataManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.manageData)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('Manage DTC master data'),
            subtitle: const Text('Add, update, delete DTC codes'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pushNamed(context, '/admin/dtc'),
          ),
        ],
      ),
    );
  }
}
