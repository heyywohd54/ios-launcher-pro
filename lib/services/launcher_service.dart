import 'package:flutter/services.dart';
import 'package:flutter_device_apps/flutter_device_apps.dart';
import 'package:torch_light/torch_light.dart';
import 'package:local_auth/local_auth.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:screen_brightness/screen_brightness.dart';

class LauncherService {
  final LocalAuthentication _localAuth = LocalAuthentication();
  double _cachedVolume = 0.4;

  static final List orderedPermissions = [
    Permission.storage,
    Permission.photos,
    Permission.phone,
    Permission.contacts,
    Permission.camera,
    Permission.systemAlertWindow,
    Permission.notification,
  ];

  Future requestSinglePermission(Permission permission) async {
    final status = await permission.request();
    return status.isGranted || status.isLimited;
  }

  Future loadInstalledApps() async {
    try {
      return await FlutterDeviceApps.listApps();
    } catch (_) {
      return [];
    }
  }

  Future openInstalledApp(String packageName) async {
    if (packageName.isEmpty) return;
    try {
      await FlutterDeviceApps.openApp(packageName);
    } catch (_) {}
  }

  Future authenticateBiometric() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      if (!canCheck && !isSupported) return false;
      return await _localAuth.authenticate(
        localizedReason: 'Biometric authentication for iOS Launcher Pro',
        options: const AuthenticationOptions(biometricOnly: false),
      );
    } on PlatformException {
      return false;
    }
  }

  Future setFlashlight(bool enable) async {
    try {
      if (enable) {
        await TorchLight.enableTorch();
      } else {
        await TorchLight.disableTorch();
      }
    } catch (_) {}
  }

  Future getBrightness() async {
    try {
      return await ScreenBrightness.instance.system;
    } catch (_) {
      return 0.7;
    }
  }

  Future setBrightness(double value) async {
    try {
      await ScreenBrightness.instance.setScreenBrightness(value.clamp(0.0, 1.0));
    } catch (_) {}
  }

  Future getVolume() async {
    return _cachedVolume;
  }

  Future setVolume(double value) async {
    _cachedVolume = value.clamp(0.0, 1.0);
  }
}
