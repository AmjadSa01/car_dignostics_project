import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';

class DtcDetailPage extends StatelessWidget {
  const DtcDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.dtcDetails)),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Code: P0300',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            SizedBox(height: 12),
            Text(
              '${AppStrings.explanation}: Engine misfire detected on multiple cylinders.',
            ),
            SizedBox(height: 12),
            Text('${AppStrings.severity}: High'),
            SizedBox(height: 12),
            Text(
              '${AppStrings.recommendedAction}: Check spark plugs, ignition coils, and fuel injectors.',
            ),
          ],
        ),
      ),
    );
  }
}
