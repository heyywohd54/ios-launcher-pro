import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class IOSSvgIcon extends StatelessWidget {
  final String svgXml;
  final double size;
  final Color? color;

  const IOSSvgIcon({
    super.key,
    required this.svgXml,
    this.size = 24,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final coloredXml = color != null
        ? svgXml.replaceAll(
            'currentColor',
            '#${color!.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}',
          )
        : svgXml;

    return SvgPicture.string(
      coloredXml,
      width: size,
      height: size,
    );
  }
}

class IOSSvgs {
  static const String lock = '''
    <svg viewBox="0 0 24 24" fill="none">
      <rect x="5" y="11" width="14" height="10" rx="3" stroke="currentColor" stroke-width="2"/>
      <path d="M8 11V7a4 4 0 0 1 8 0v4" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
    </svg>
  ''';

  static const String flashlight = '''
    <svg viewBox="0 0 24 24" fill="none">
      <path d="M7 3h10l-2 5v12a1 1 0 0 1-1 1h-4a1 1 0 0 1-1-1V8L7 3Z" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/>
      <circle cx="12" cy="13" r="1.5" fill="currentColor"/>
    </svg>
  ''';

  static const String camera = '''
    <svg viewBox="0 0 24 24" fill="none">
      <rect x="3" y="6" width="18" height="13" rx="3" stroke="currentColor" stroke-width="1.8"/>
      <circle cx="12" cy="12.5" r="3.5" stroke="currentColor" stroke-width="1.8"/>
      <path d="M8.5 6 10 4h4l1.5 2" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/>
    </svg>
  ''';

  static const String wifi = '''
    <svg viewBox="0 0 24 24" fill="none">
      <path d="M3.5 9.5a13 13 0 0 1 17 0" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
      <path d="M7 13a8 8 0 0 1 10 0" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
      <path d="M10.5 16.5a3.5 3.5 0 0 1 3 0" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
      <circle cx="12" cy="19" r="1.3" fill="currentColor"/>
    </svg>
  ''';

  static const String bluetooth = '''
    <svg viewBox="0 0 24 24" fill="none">
      <path d="M7 7l10 10-5 4V3l5 4L7 17" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>
    </svg>
  ''';
}
