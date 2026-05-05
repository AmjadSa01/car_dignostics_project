import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';

class FeaturesPage extends StatelessWidget {
  const FeaturesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = <({IconData icon, String title, String route})>[
      (
        icon: Icons.car_repair_rounded,
        title: AppStrings.connectObd,
        route: '/owner/obd-connection',
      ),
      (
        icon: Icons.car_crash_outlined,
        title: AppStrings.alerts,
        route: '/owner/alerts',
      ),
      (
        icon: Icons.speed_rounded,
        title: AppStrings.realTimeMeasurementPlain,
        route: '/dashboard',
      ),
      (
        icon: Icons.assignment_rounded,
        title: AppStrings.previousDiagnoses,
        route: '/owner/diagnosis',
      ),
      (
        icon: Icons.error_outline_rounded,
        title: AppStrings.dtcCodes,
        route: '/owner/dtc-codes',
      ),
      (
        icon: Icons.build_circle_outlined,
        title: AppStrings.displayMalfunctions,
        route: '/owner/malfunctions',
      ),
    ];

    return Scaffold(
      body: Container(
        color: const Color(0xFFECE8EA),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: -70,
                left: -70,
                child: Container(
                  width: 230,
                  height: 150,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF7F8FA),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                top: -34,
                right: -36,
                child: Container(
                  width: 170,
                  height: 170,
                  decoration: const BoxDecoration(
                    color: Color(0xFFD2D7E4),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 82,
                bottom: 0,
                child: Container(color: const Color(0xFFC8CCDB)),
              ),
              Positioned(
                left: -70,
                bottom: -100,
                child: Container(
                  width: 320,
                  height: 260,
                  decoration: const BoxDecoration(
                    color: Color(0xFFD4D8E4),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.keyboard_double_arrow_left_rounded,
                          size: 36,
                          color: Color(0xFFC7C7C7),
                        ),
                      ),
                    ),
                    const SizedBox(height: 58),
                    Expanded(
                      child: GridView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: items.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 22,
                              mainAxisSpacing: 30,
                              childAspectRatio: 0.86,
                            ),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return InkWell(
                            onTap: () =>
                                Navigator.pushNamed(context, item.route),
                            child: Column(
                              children: [
                                Container(
                                  width: 92,
                                  height: 92,
                                  color: const Color(0xFFF5F6F8),
                                  child: Icon(
                                    item.icon,
                                    color: const Color(0xFF29B7E8),
                                    size: 54,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  item.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontFamily: 'Georgia',
                                    color: Colors.black,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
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
