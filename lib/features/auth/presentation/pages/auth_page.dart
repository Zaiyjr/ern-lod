import 'package:flutter/cupertino.dart';

import 'login_page.dart';
import 'otp_page.dart';
import 'welcome_page.dart';

enum _AuthMode { onboarding, login, otp }

/// Entry page for unauthenticated users:
/// 3-slide onboarding preview (once per session) → phone/Google sign-in → OTP.
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  static bool _hasSeenOnboarding = false;

  late _AuthMode _mode =
      _hasSeenOnboarding ? _AuthMode.login : _AuthMode.onboarding;
  String _pendingPhone = '';

  void _setMode(_AuthMode mode) {
    setState(() {
      _mode = mode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: switch (_mode) {
        _AuthMode.onboarding => WelcomePage(
            key: const ValueKey('WelcomePage'),
            onFinished: () {
              _hasSeenOnboarding = true;
              _setMode(_AuthMode.login);
            },
          ),
        _AuthMode.login => LoginPage(
            key: const ValueKey('LoginPage'),
            onPhoneSubmitted: (phone) {
              _pendingPhone = phone;
              _setMode(_AuthMode.otp);
            },
          ),
        _AuthMode.otp => OtpPage(
            key: const ValueKey('OtpPage'),
            phoneNumber: _pendingPhone,
            onBack: () => _setMode(_AuthMode.login),
          ),
      },
    );
  }
}
