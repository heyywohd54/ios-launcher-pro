import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/ios_theme.dart';

enum IslandMode { idle, music, call, charging, notification }

class DynamicIsland extends StatelessWidget {
  final IslandMode mode;
  final String title;
  final String subtitle;
  final bool isPlaying;
  final VoidCallback? onTogglePlay;
  final VoidCallback? onTap;

  const DynamicIsland({
    super.key,
    required this.mode,
    this.title = '',
    this.subtitle = '',
    this.isPlaying = false,
    this.onTogglePlay,
    this.onTap,
  });

  double get _width {
    switch (mode) {
      case IslandMode.idle:
        return 126;
      case IslandMode.charging:
        return 190;
      case IslandMode.music:
      case IslandMode.call:
      case IslandMode.notification:
        return 320;
    }
  }

  double get _height {
    switch (mode) {
      case IslandMode.idle:
        return 36;
      case IslandMode.charging:
        return 42;
      case IslandMode.music:
      case IslandMode.call:
      case IslandMode.notification:
        return 74;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        width: _width,
        height: _height,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: IOSColors.black,
          borderRadius: BorderRadius.circular(38),
        ),
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    switch (mode) {
      case IslandMode.idle:
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              width: 11,
              height: 11,
              decoration: const BoxDecoration(
                color: Color(0xFF141418),
                shape: BoxShape.circle,
              ),
            ),
          ],
        );
      case IslandMode.music:
        return Row(
          children: [
            const Icon(CupertinoIcons.music_note_2, color: IOSColors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.isEmpty ? 'تشغيل صوتي' : title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: IOSColors.white, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    subtitle.isEmpty ? 'الجزيرة الديناميكية' : subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onTogglePlay,
              icon: Icon(
                isPlaying ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill,
                color: IOSColors.white,
                size: 20,
              ),
            ),
          ],
        );
      case IslandMode.call:
        return Row(
          children: [
            const Icon(CupertinoIcons.phone_fill, color: Color(0xFF34C759), size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title.isEmpty ? 'مكالمة واردة' : title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: IOSColors.white, fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            const Icon(CupertinoIcons.phone_down_fill, color: Color(0xFFFF3B30), size: 22),
            const SizedBox(width: 12),
            const Icon(CupertinoIcons.phone_fill, color: Color(0xFF34C759), size: 22),
          ],
        );
      case IslandMode.charging:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Icon(CupertinoIcons.bolt_fill, color: Color(0xFF30D158), size: 18),
            Text(
              title.isEmpty ? '100%' : title,
              style: const TextStyle(color: Color(0xFF30D158), fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ],
        );
      case IslandMode.notification:
        return Row(
          children: [
            const Icon(CupertinoIcons.bell_fill, color: IOSColors.blue, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.isEmpty ? 'إشعار جديد' : title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: IOSColors.white, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        );
    }
  }
}
