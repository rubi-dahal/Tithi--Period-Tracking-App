import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Fingerprint or face unlock through the system prompt.
abstract interface class BiometricGateway {
  /// Whether the phone has a fingerprint or face enrolled.
  Future<bool> isAvailable();

  /// Shows the system prompt; true when the user is recognised.
  Future<bool> authenticate(String reason);
}

class LocalAuthBiometricGateway implements BiometricGateway {
  LocalAuthBiometricGateway([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      if (!await _auth.isDeviceSupported()) return false;
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } on Object {
      // Locked out, cancelled or not set up: the PIN still works.
      return false;
    }
  }
}

/// The Android side of the privacy settings (see MainActivity.kt).
abstract interface class PrivacyPlatform {
  /// Blank the app's preview in the recent-apps screen.
  Future<void> setHideInRecents(bool hide);

  /// Switch the launcher to the neutral "Planner" icon and name.
  Future<void> setDiscreetIcon(bool discreet);

  /// Whether battery saver is on (animations are then reduced).
  Future<bool> isPowerSaveMode();
}

class ChannelPrivacyPlatform implements PrivacyPlatform {
  const ChannelPrivacyPlatform();

  static const _channel = MethodChannel('tithi/privacy');

  @override
  Future<void> setHideInRecents(bool hide) =>
      _channel.invokeMethod<void>('setHideInRecents', hide);

  @override
  Future<void> setDiscreetIcon(bool discreet) =>
      _channel.invokeMethod<void>('setDiscreetIcon', discreet);

  @override
  Future<bool> isPowerSaveMode() async =>
      await _channel.invokeMethod<bool>('isPowerSaveMode') ?? false;
}
