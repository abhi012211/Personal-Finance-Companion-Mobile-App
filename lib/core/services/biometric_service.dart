import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';

class BiometricService {
  final LocalAuthentication auth = LocalAuthentication();

  Future<bool> isAvailable() async {
    final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
    final bool canAuthenticate = canAuthenticateWithBiometrics || await auth.isDeviceSupported();
    return canAuthenticate;
  }

  Future<bool> authenticate() async {
    try {
      final bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Please authenticate to access ZenPocket',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false, // Allows PIN/Pattern fallback
        ),
        authMessages: <AuthMessages>[
          AndroidAuthMessages(
            signInTitle: 'Biometric login required',
            biometricHint: 'Authenticate to continue',
          ),
          IOSAuthMessages(
            cancelButton: 'Cancel',
          ),
        ],
      );
      return didAuthenticate;
    } on PlatformException {
      return false;
    }
  }
}
