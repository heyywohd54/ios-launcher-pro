import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../services/launcher_service.dart';
import '../theme/ios_theme.dart';
import 'ios_svg_icons.dart';

class ControlCenterSheet extends StatefulWidget {
  final LauncherService service;
  final VoidCallback onClose;

  const ControlCenterSheet({
    super.key,
    required this.service,
    required this.onClose,
  });

  @override
  State<ControlCenterSheet> createState() => _ControlCenterSheetState();
}

class _ControlCenterSheetState extends State<ControlCenterSheet> {
  bool wifi = true;
  bool bluetooth = true;
  bool airplane = false;
  bool doNotDisturb = false;
  bool torchOn = false;
  bool rotationLock = false;
  bool lowPower = false;
  double brightness = 0.7;
  double volume = 0.6;

  @override
  void initState() {
    super.initState();
    _loadHardwareValues();
  }

  Future<void> _loadHardwareValues() async {
    final b = await widget.service.getBrightness();
    final v = await widget.service.getVolume();
    if (mounted) {
      setState(() {
        brightness = b;
        volume = v;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: IOSColors.black.withValues(alpha: 0.55),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Control Center',
                    style: TextStyle(color: IOSColors.white, fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  IconButton(
                    onPressed: widget.onClose,
                    icon: const Icon(CupertinoIcons.xmark_circle_fill, color: Colors.white70),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: IOSColors.darkSurface,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _CircleToggle(
                                active: airplane,
                                activeColor: const Color(0xFFFF9500),
                                onTap: () => setState(() => airplane = !airplane),
                                child: const Icon(CupertinoIcons.airplane, color: IOSColors.white, size: 22),
                              ),
                              _CircleToggle(
                                active: wifi,
                                activeColor: IOSColors.blue,
                                onTap: () => setState(() => wifi = !wifi),
                                child: const IOSSvgIcon(svgXml: IOSSvgs.wifi, color: IOSColors.white, size: 20),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _CircleToggle(
                                active: bluetooth,
                                activeColor: IOSColors.blue,
                                onTap: () => setState(() => bluetooth = !bluetooth),
                                child: const IOSSvgIcon(svgXml: IOSSvgs.bluetooth, color: IOSColors.white, size: 20),
                              ),
                              _CircleToggle(
                                active: lowPower,
                                activeColor: const Color(0xFFFFCC00),
                                onTap: () => setState(() => lowPower = !lowPower),
                                child: const Icon(CupertinoIcons.battery_25, color: IOSColors.white, size: 22),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      children: [
                        _TileButton(
                          label: 'Focus',
                          active: doNotDisturb,
                          activeColor: const Color(0xFF5856D6),
                          icon: CupertinoIcons.moon_fill,
                          onTap: () => setState(() => doNotDisturb = !doNotDisturb),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _TileButton(
                                label: 'Lock',
                                active: rotationLock,
                                activeColor: const Color(0xFFFF2D55),
                                icon: CupertinoIcons.lock_rotation,
                                onTap: () => setState(() => rotationLock = !rotationLock),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _TileButton(
                                label: 'Torch',
                                active: torchOn,
                                activeColor: const Color(0xFFFFCC00),
                                icon: CupertinoIcons.lightbulb_fill,
                                onTap: () async {
                                  final next = !torchOn;
                                  await widget.service.setFlashlight(next);
                                  setState(() => torchOn = next);
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _VerticalSliderCard(
                      label: 'Brightness',
                      value: brightness,
                      icon: CupertinoIcons.sun_max_fill,
                      onChanged: (val) async {
                        setState(() => brightness = val);
                        await widget.service.setBrightness(val);
                      },
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _VerticalSliderCard(
                      label: 'Volume',
                      value: volume,
                      icon: CupertinoIcons.speaker_3_fill,
                      onChanged: (val) async {
                        setState(() => volume = val);
                        await widget.service.setVolume(val);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleToggle extends StatelessWidget {
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;
  final Widget child;

  const _CircleToggle({
    required this.active,
    required this.activeColor,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: 22,
        backgroundColor: active ? activeColor : Colors.white24,
        child: child,
      ),
    );
  }
}

class _TileButton extends StatelessWidget {
  final String label;
  final bool active;
  final Color activeColor;
  final IconData icon;
  final VoidCallback onTap;

  const _TileButton({
    required this.label,
    required this.active,
    required this.activeColor,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: active ? activeColor : IOSColors.darkSurface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: IOSColors.white, size: 20),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: IOSColors.white, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerticalSliderCard extends StatelessWidget {
  final String label;
  final double value;
  final IconData icon;
  final ValueChanged<double> onChanged;

  const _VerticalSliderCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: IOSColors.darkSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: IOSColors.white,
              inactiveTrackColor: Colors.white24,
              thumbColor: IOSColors.white,
            ),
            child: Slider(value: value, onChanged: onChanged),
          ),
          Icon(icon, color: IOSColors.white, size: 24),
        ],
      ),
    );
  }
}
