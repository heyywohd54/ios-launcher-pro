import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../services/launcher_service.dart';
import '../theme/ios_theme.dart';
import '../widgets/dynamic_island.dart';
import '../widgets/ios_svg_icons.dart';

class LockScreen extends StatefulWidget {
  final LauncherService service;
  final String wallpaperUrl;
  final String pinCode;
  final VoidCallback onUnlock;
  final VoidCallback onOpenCamera;

  const LockScreen({
    super.key,
    required this.service,
    required this.wallpaperUrl,
    required this.pinCode,
    required this.onUnlock,
    required this.onOpenCamera,
  });

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  bool _torchActive = false;
  bool _showPinPad = false;
  String _enteredPin = '';
  String _pinError = '';

  void _onDigitTap(String digit) {
    if (_enteredPin.length >= 4) return;
    setState(() {
      _pinError = '';
      _enteredPin += digit;
    });
    if (_enteredPin.length == 4) {
      if (_enteredPin == widget.pinCode) {
        widget.onUnlock();
      } else {
        setState(() {
          _pinError = 'Invalid PIN';
          _enteredPin = '';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final timeText = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      body: GestureDetector(
        onVerticalDragEnd: (details) {
          if ((details.primaryVelocity ?? 0) < -350) {
            setState(() => _showPinPad = true);
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              widget.wallpaperUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF1B3B6F), Color(0xFF0A1128), Color(0xFF3A0CA3)],
                  ),
                ),
              ),
            ),
            Container(color: Colors.black.withOpacity(0.25)),
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 6),
                  const DynamicIsland(mode: IslandMode.idle),
                  const SizedBox(height: 28),
                  const IOSSvgIcon(svgXml: IOSSvgs.lock, size: 22, color: IOSColors.white),
                  const SizedBox(height: 8),
                  Text(
                    timeText,
                    style: const TextStyle(
                      color: IOSColors.white,
                      fontSize: 76,
                      fontWeight: FontWeight.w200,
                      letterSpacing: -2,
                    ),
                  ),
                  Text(
                    '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
                    style: const TextStyle(color: IOSColors.white, fontSize: 17, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 24),
                  if (_showPinPad) _buildPinPad() else _buildLockCard(),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () async {
                            final next = !_torchActive;
                            await widget.service.setFlashlight(next);
                            setState(() => _torchActive = next);
                          },
                          child: CircleAvatar(
                            radius: 25,
                            backgroundColor: _torchActive ? IOSColors.white : Colors.black45,
                            child: IOSSvgIcon(
                              svgXml: IOSSvgs.flashlight,
                              color: _torchActive ? IOSColors.black : IOSColors.white,
                              size: 22,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            final ok = await widget.service.authenticateBiometric();
                            if (ok) {
                              widget.onUnlock();
                            } else {
                              setState(() => _showPinPad = true);
                            }
                          },
                          child: const Text(
                            'Swipe up or Biometric',
                            style: TextStyle(color: IOSColors.white, fontSize: 13),
                          ),
                        ),
                        GestureDetector(
                          onTap: widget.onOpenCamera,
                          child: const CircleAvatar(
                            radius: 25,
                            backgroundColor: Colors.black45,
                            child: IOSSvgIcon(
                              svgXml: IOSSvgs.camera,
                              color: IOSColors.white,
                              size: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLockCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        children: [
          Icon(CupertinoIcons.bell_circle_fill, color: IOSColors.blue, size: 28),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('iOS Launcher Pro', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                Text('Lock Screen Ready', style: TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinPad() {
    return Column(
      children: [
        const Text('Enter Passcode', style: TextStyle(color: IOSColors.white, fontSize: 16)),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (i) {
            final filled = i < _enteredPin.length;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? IOSColors.white : Colors.transparent,
                border: Border.all(color: IOSColors.white, width: 1.5),
              ),
            );
          }),
        ),
        if (_pinError.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(_pinError, style: const TextStyle(color: Color(0xFFFF453A), fontSize: 13)),
        ],
        const SizedBox(height: 16),
        for (final row in [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: row.map((d) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: GestureDetector(
                    onTap: () => _onDigitTap(d),
                    child: CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white24,
                      child: Text(d, style: const TextStyle(color: IOSColors.white, fontSize: 24)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () => setState(() {
                  _showPinPad = false;
                  _enteredPin = '';
                }),
                child: const Text('Cancel', style: TextStyle(color: IOSColors.white)),
              ),
              const SizedBox(width: 24),
              GestureDetector(
                onTap: () => _onDigitTap('0'),
                child: const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white24,
                  child: Text('0', style: TextStyle(color: IOSColors.white, fontSize: 24)),
                ),
              ),
              const SizedBox(width: 24),
              IconButton(
                onPressed: () {
                  if (_enteredPin.isNotEmpty) {
                    setState(() => _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1));
                  }
                },
                icon: const Icon(CupertinoIcons.delete_left, color: IOSColors.white),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
