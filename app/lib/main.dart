import 'package:flutter/material.dart';
import 'core/i18n/app_strings.dart';
import 'core/theme/app_design_tokens.dart';
import 'features/admin/presentation/pages/admin_alerts_page.dart';
import 'features/admin/presentation/pages/admin_dashboard_page.dart';
import 'features/admin/presentation/pages/admin_malfunctions_page.dart';
import 'features/admin/presentation/pages/admin_sign_in_page.dart';
import 'features/admin/presentation/pages/data_management_page.dart';
import 'features/admin/presentation/pages/dtc_form_page.dart';
import 'features/admin/presentation/pages/dtc_management_page.dart';
import 'features/admin/presentation/pages/user_form_page.dart';
import 'features/admin/presentation/pages/user_management_page.dart';
import 'features/auth/presentation/pages/forgot_password_page.dart';
import 'features/auth/presentation/pages/get_started_page.dart';
import 'features/auth/presentation/pages/sign_in_page.dart';
import 'features/auth/presentation/pages/sign_up_page.dart';
import 'features/home/presentation/pages/dashboard_page.dart';
import 'features/home/presentation/pages/features_page.dart';
import 'features/owner/presentation/pages/alert_detail_page.dart';
import 'features/owner/presentation/pages/alerts_page.dart';
import 'features/owner/presentation/pages/delete_account_page.dart';
import 'features/owner/presentation/pages/diagnosis_result_page.dart';
import 'features/owner/presentation/pages/dtc_codes_page.dart';
import 'features/owner/presentation/pages/dtc_detail_page.dart';
import 'features/owner/presentation/pages/malfunction_detail_page.dart';
import 'features/owner/presentation/pages/malfunctions_page.dart';
import 'features/owner/presentation/pages/obd_connection_page.dart';
import 'features/owner/presentation/pages/profile_page.dart';
import 'features/owner/presentation/pages/vehicle_form_page.dart';
import 'features/owner/presentation/pages/vehicle_list_page.dart';

void main() {
  runApp(const CarDiagnosticsApp());
}

class CarDiagnosticsApp extends StatelessWidget {
  const CarDiagnosticsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppStrings.appTitle,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color.fromARGB(255, 230, 233, 239),
        useMaterial3: true,
        fontFamily: 'Georgia',
      ),
    
      initialRoute: '/',
      routes: {
        '/': (_) => const GetStartedPage(),
        '/sign-in': (_) => const SignInPage(),
        '/sign-up': (_) => const SignUpPage(),
        '/forgot-password': (_) => const ForgotPasswordPage(),
        '/dashboard': (_) => const DashboardPage(),
        '/features': (_) => const FeaturesPage(),
        '/owner/profile': (_) => const ProfilePage(),
        '/owner/delete-account': (_) => const DeleteAccountPage(),
        '/owner/vehicles':     (_) => const VehicleListPage(),
        '/owner/vehicles/add': (_) => const VehicleFormPage(),
        '/owner/obd-connection': (_) => const ObdConnectionPage(),
        '/owner/dtc-codes': (_) => const DtcCodesPage(),
        '/owner/dtc-detail': (_) => const DtcDetailPage(),
        '/owner/diagnosis': (_) => const DiagnosisResultPage(),
        '/owner/malfunctions': (_) => const MalfunctionsPage(),
        '/owner/malfunction-detail': (_) => const MalfunctionDetailPage(),
        '/owner/alerts': (_) => const AlertsPage(),
        '/owner/alert-detail': (_) => const AlertDetailPage(),
        '/admin/sign-in': (_) => const AdminSignInPage(),
        '/admin/dashboard': (_) => const AdminDashboardPage(),
        '/admin/users': (_) => const UserManagementPage(),
        '/admin/users/create': (_) => const UserFormPage(isEdit: false),
        '/admin/users/edit': (ctx) {
          final user =
              ModalRoute.of(ctx)!.settings.arguments as Map<String, dynamic>?;
          return UserFormPage(isEdit: true, user: user);
        },
        '/admin/data': (_) => const DataManagementPage(),
        '/admin/alerts': (_) => const AdminAlertsPage(),
        '/admin/malfunctions': (_) => const AdminMalfunctionsPage(),
        '/admin/dtc': (_) => const DtcManagementPage(),
        '/admin/dtc/create': (_) => const DtcFormPage(isEdit: false),
        '/admin/dtc/edit': (ctx) {
          final dtc =
              ModalRoute.of(ctx)!.settings.arguments as Map<String, dynamic>?;
          return DtcFormPage(isEdit: true, dtc: dtc);
        },
      },
    );
  }
}
