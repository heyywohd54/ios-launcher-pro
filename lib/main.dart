import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/lock_screen.dart';
import 'screens/permission_onboarding_screen.dart';
import 'screens/system_apps_screen.dart';
import 'services/launcher_service.dart';
import 'theme/ios_theme.dart';
import 'widgets/control_center.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const IOSLauncherProApp());
}

class IOSLauncherProApp extends StatefulWidget {
  const IOSLauncherProApp({super.key});

  @override
  State<IOSLauncherProApp> createState() => _IOSLauncherProAppState();
}

class _IOSLauncherProAppState extends State<IOSLauncherProApp> {
  final LauncherService _service = LauncherService();

  bool _permissionsDone = false;
  bool _isLocked = true;
  bool _showControlCenter = false;
  String _userName = 'iOS User';
  String _pinCode = '1234';

  static const List<String> _iosWallpapers = [
    'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1080',
    'https://images.unsplash.com/photo-1519681393784-d120267933ba?w=1080',
    'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=1080',
    'https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=1080',
    'https://images.unsplash.com/photo-1518837695005-2083093ee35b?w=1080',
    'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=1080',
  ];

  late String _selectedWallpaper = _iosWallpapers.first;

  @override
  Widget build(BuildContext context) {
    Widget currentView;

    if (!_permissionsDone) {
      currentView = PermissionOnboardingScreen(
        service: _service,
        onCompleted: () => setState(() => _permissionsDone = true),
      );
    } else if (_isLocked) {
      currentView = LockScreen(
        service: _service,
        wallpaperUrl: _selectedWallpaper,
        pinCode: _pinCode,
        onUnlock: () => setState(() => _isLocked = false),
        onOpenCamera: () {
          setState(() => _isLocked = false);
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => SystemAppDetailScreen(
                appName: 'Camera',
                currentUserName: _userName,
                currentPin: _pinCode,
                wallpapers: _iosWallpapers,
                selectedWallpaper: _selectedWallpaper,
                onNameChanged: (v) => setState(() => _userName = v),
                onPinChanged: (v) => setState(() => _pinCode = v),
                onWallpaperChanged: (v) => setState(() => _selectedWallpaper = v),
              ),
            ),
          );
        },
      );
    } else {
      currentView = HomeScreen(
        service: _service,
        wallpaperUrl: _selectedWallpaper,
        userName: _userName,
        pinCode: _pinCode,
        wallpapers: _iosWallpapers,
        onNameChanged: (v) => setState(() => _userName = v),
        onPinChanged: (v) => setState(() => _pinCode = v),
        onWallpaperChanged: (v) => setState(() => _selectedWallpaper = v),
        onOpenControlCenter: () => setState(() => _showControlCenter = true),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'iOS Launcher Pro',
      theme: IOSTheme.theme,
      home: Stack(
        children: [
          currentView,
          if (_showControlCenter)
            ControlCenterSheet(
              service: _service,
              onClose: () => setState(() => _showControlCenter = false),
            ),
        ],
      ),
    );
  }
}
