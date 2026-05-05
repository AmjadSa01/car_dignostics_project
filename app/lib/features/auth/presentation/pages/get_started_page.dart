import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/auth_service.dart';

class GetStartedPage extends StatefulWidget {
  const GetStartedPage({super.key});

  @override
  State<GetStartedPage> createState() => _GetStartedPageState();
}

class _GetStartedPageState extends State<GetStartedPage> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final role = await AuthService.getSavedRole();
    if (!mounted) return;
    if (role == 'admin') {
      Navigator.pushReplacementNamed(context, '/admin/dashboard');
    } else if (role == 'owner') {
      Navigator.pushReplacementNamed(context, '/dashboard');
    }
    // No saved session — stay on this page.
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 18,
                ),
                child: Column(
                  children: [
                    const Spacer(flex: 6),
                    const Icon(
                      Icons.car_repair_rounded,
                      size: 64,
                      color: Color(0xFF1CB3E7),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      AppStrings.getStarted,
                      style: TextStyle(
                        fontSize: 44,
                        fontFamily: 'Georgia',
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const Spacer(flex: 9),
                    _PillButton(
                      text: AppStrings.signUp,
                      onPressed: () => Navigator.pushNamed(context, '/sign-up'),
                    ),
                    const SizedBox(height: 18),
                    _PillButton(
                      text: AppStrings.signIn,
                      onPressed: () => Navigator.pushNamed(context, '/sign-in'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/admin/sign-in'),
                      child: const Text(
                        AppStrings.adminSignIn,
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Georgia',
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 34),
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

class _PillButton extends StatelessWidget {
  const _PillButton({required this.text, required this.onPressed});

  final String text;
  final VoidCallback onPressed;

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
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 28,
            fontFamily: 'Georgia',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
