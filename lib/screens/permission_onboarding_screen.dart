import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../services/launcher_service.dart';
import '../theme/ios_theme.dart';

class PermissionOnboardingScreen extends StatefulWidget {
  final LauncherService service;
  final VoidCallback onCompleted;

  const PermissionOnboardingScreen({
    super.key,
    required this.service,
    required this.onCompleted,
  });

  @override
  State<PermissionOnboardingScreen> createState() => _PermissionOnboardingScreenState();
}

class _PermissionOnboardingScreenState extends State<PermissionOnboardingScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final permissions = LauncherService.orderedPermissions;
    final current = permissions[_index];

    return Scaffold(
      backgroundColor: IOSColors.lightBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(CupertinoIcons.shield_lefthalf_fill, size: 68, color: IOSColors.blue),
              const SizedBox(height: 20),
              Text(
                'Permission (${_index + 1}/${permissions.length})',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: IOSColors.black),
              ),
              const SizedBox(height: 12),
              Text(
                current.toString().split('.').last,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: IOSColors.blue),
              ),
              const SizedBox(height: 14),
              const Text(
                'نحتاج هذه الصلاحية لعرض تطبيقاتك مثل الايفون',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: IOSColors.black),
              ),
              const SizedBox(height: 36),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: IOSColors.blue,
                    foregroundColor: IOSColors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () async {
                    await widget.service.requestSinglePermission(current);
                    if (_index < permissions.length - 1) {
                      setState(() => _index++);
                    } else {
                      widget.onCompleted();
                    }
                  },
                  child: const Text('Allow', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
              TextButton(
                onPressed: () {
                  if (_index < permissions.length - 1) {
                    setState(() => _index++);
                  } else {
                    widget.onCompleted();
                  }
                },
                child: const Text('Skip', style: TextStyle(color: IOSColors.blue)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
