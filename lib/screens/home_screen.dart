import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../services/launcher_service.dart';
import '../theme/ios_theme.dart';
import '../widgets/dynamic_island.dart';
import 'system_apps_screen.dart';

class HomeScreen extends StatefulWidget {
  final LauncherService service;
  final String wallpaperUrl;
  final String userName;
  final String pinCode;
  final List wallpapers;
  final Function(String) onNameChanged;
  final Function(String) onPinChanged;
  final Function(String) onWallpaperChanged;
  final VoidCallback onOpenControlCenter;

  const HomeScreen({
    super.key,
    required this.service,
    required this.wallpaperUrl,
    required this.userName,
    required this.pinCode,
    required this.wallpapers,
    required this.onNameChanged,
    required this.onPinChanged,
    required this.onWallpaperChanged,
    required this.onOpenControlCenter,
  });

  @override
  State createState() => _HomeScreenState();
}

class _HomeScreenState extends State {
  List _installedApps = [];
  String _searchQuery = '';
  bool _showSearch = false;

  late LauncherService _service;
  late String _wallpaperUrl;
  late String _userName;
  late String _pinCode;
  late List _wallpapers;
  late Function(String) _onNameChanged;
  late Function(String) _onPinChanged;
  late Function(String) _onWallpaperChanged;
  late VoidCallback _onOpenControlCenter;

  static final List _systemApps = [
    {'name': 'Phone', 'icon': CupertinoIcons.phone_fill, 'color': Color(0xFF34C759)},
    {'name': 'Messages', 'icon': CupertinoIcons.chat_bubble_fill, 'color': Color(0xFF30D158)},
    {'name': 'Safari', 'icon': CupertinoIcons.compass_fill, 'color': Color(0xFF007AFF)},
    {'name': 'Camera', 'icon': CupertinoIcons.camera_fill, 'color': Color(0xFF636366)},
    {'name': 'Photos', 'icon': CupertinoIcons.photo_fill_on_rectangle_fill, 'color': Color(0xFFFF2D55)},
    {'name': 'Settings', 'icon': CupertinoIcons.settings, 'color': Color(0xFF8E8E93)},
    {'name': 'Clock', 'icon': CupertinoIcons.clock_fill, 'color': Color(0xFFFF9500)},
    {'name': 'Weather', 'icon': CupertinoIcons.cloud_sun_fill, 'color': Color(0xFF5AC8FA)},
    {'name': 'Calculator', 'icon': CupertinoIcons.plus_slash_minus, 'color': Color(0xFFFF9F0A)},
    {'name': 'Files', 'icon': CupertinoIcons.folder_fill, 'color': Color(0xFF0A84FF)},
    {'name': 'Wallet', 'icon': CupertinoIcons.creditcard_fill, 'color': Color(0xFF1C1C1E)},
    {'name': 'App Store', 'icon': CupertinoIcons.bag_fill, 'color': Color(0xFF007AFF)},
  ];

  @override
  void initState() {
    super.initState();
    final dynamic w = widget;
    _service = w.service;
    _wallpaperUrl = w.wallpaperUrl;
    _userName = w.userName;
    _pinCode = w.pinCode;
    _wallpapers = w.wallpapers;
    _onNameChanged = w.onNameChanged;
    _onPinChanged = w.onPinChanged;
    _onWallpaperChanged = w.onWallpaperChanged;
    _onOpenControlCenter = w.onOpenControlCenter;
    _loadApps();
  }

  @override
  void didUpdateWidget(covariant StatefulWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final dynamic w = widget;
    _service = w.service;
    _wallpaperUrl = w.wallpaperUrl;
    _userName = w.userName;
    _pinCode = w.pinCode;
    _wallpapers = w.wallpapers;
    _onNameChanged = w.onNameChanged;
    _onPinChanged = w.onPinChanged;
    _onWallpaperChanged = w.onWallpaperChanged;
    _onOpenControlCenter = w.onOpenControlCenter;
  }

  Future _loadApps() async {
    final apps = await _service.loadInstalledApps();
    if (mounted) {
      setState(() => _installedApps = apps);
    }
  }

  void _openSystemApp(String name) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, __, ___) => SystemAppDetailScreen(
          appName: name,
          currentUserName: _userName,
          currentPin: _pinCode,
          wallpapers: _wallpapers,
          selectedWallpaper: _wallpaperUrl,
          onNameChanged: (val) {
            _userName = val;
            _onNameChanged(val);
          },
          onPinChanged: (val) {
            _pinCode = val;
            _onPinChanged(val);
          },
          onWallpaperChanged: (val) {
            setState(() => _wallpaperUrl = val);
            _onWallpaperChanged(val);
          },
        ),
        transitionsBuilder: (_, anim, __, child) {
          return ScaleTransition(
            scale: Tween(begin: 0.9, end: 1.0).animate(
              CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
            ),
            child: FadeTransition(opacity: anim, child: child),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredInstalled = _installedApps.where((a) {
      final title = (a.appName ?? a.packageName ?? '').toString().toLowerCase();
      return title.contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      body: GestureDetector(
        onVerticalDragEnd: (details) {
          final v = details.primaryVelocity ?? 0;
          if (v > 450) {
            _onOpenControlCenter();
          } else if (v < -350) {
            setState(() => _showSearch = !_showSearch);
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              _wallpaperUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: const Color(0xFF1C2541)),
            ),
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 6),
                  const DynamicIsland(mode: IslandMode.idle),
                  if (_showSearch)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                      child: CupertinoSearchTextField(
                        backgroundColor: IOSColors.white.withOpacity(0.9),
                        placeholder: 'Search',
                        onChanged: (val) => setState(() => _searchQuery = val),
                      ),
                    ),
                  Expanded(
                    child: PageView(
                      children: [
                        _buildSystemGridPage(),
                        _buildInstalledAppsPage(filteredInstalled),
                      ],
                    ),
                  ),
                  _buildDock(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemGridPage() {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      itemCount: _systemApps.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (_, index) {
        final item = _systemApps[index];
        return GestureDetector(
          onTap: () => _openSystemApp(item['name'] as String),
          child: Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: item['color'] as Color,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(item['icon'] as IconData, color: IOSColors.white, size: 30),
              ),
              const SizedBox(height: 6),
              Text(
                item['name'] as String,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: IOSColors.white, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInstalledAppsPage(List apps) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      itemCount: apps.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (_, index) {
        final app = apps[index];
        final pkg = (app.packageName ?? '').toString();
        final title = (app.appName ?? (pkg.isNotEmpty ? pkg : 'App')).toString();
        return GestureDetector(
          onTap: () => _service.openInstalledApp(pkg),
          child: Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: IOSColors.blue,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(CupertinoIcons.app_fill, color: IOSColors.white, size: 30),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: IOSColors.white, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDock() {
    final dockItems = _systemApps.take(4).toList();
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 6, 18, 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.26),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: dockItems.map((item) {
          return GestureDetector(
            onTap: () => _openSystemApp(item['name'] as String),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: item['color'] as Color,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(item['icon'] as IconData, color: IOSColors.white, size: 28),
            ),
          );
        }).toList(),
      ),
    );
  }
}
