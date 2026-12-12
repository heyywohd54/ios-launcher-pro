import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/ios_theme.dart';

class SystemAppDetailScreen extends StatefulWidget {
  final String appName;
  final String currentUserName;
  final String currentPin;
  final List<String> wallpapers;
  final String selectedWallpaper;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onPinChanged;
  final ValueChanged<String> onWallpaperChanged;

  const SystemAppDetailScreen({
    super.key,
    required this.appName,
    required this.currentUserName,
    required this.currentPin,
    required this.wallpapers,
    required this.selectedWallpaper,
    required this.onNameChanged,
    required this.onPinChanged,
    required this.onWallpaperChanged,
  });

  @override
  State<SystemAppDetailScreen> createState() => _SystemAppDetailScreenState();
}

class _SystemAppDetailScreenState extends State<SystemAppDetailScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _pinCtrl;
  String _calcDisplay = '0';
  double? _firstOperand;
  String? _operator;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.currentUserName);
    _pinCtrl = TextEditingController(text: widget.currentPin);
  }

  void _pressCalc(String key) {
    setState(() {
      if (key == 'C') {
        _calcDisplay = '0';
        _firstOperand = null;
        _operator = null;
      } else if (['+', '-', '×', '÷'].contains(key)) {
        _firstOperand = double.tryParse(_calcDisplay) ?? 0;
        _operator = key;
        _calcDisplay = '0';
      } else if (key == '=') {
        final second = double.tryParse(_calcDisplay) ?? 0;
        final first = _firstOperand ?? 0;
        double res = second;
        if (_operator == '+') res = first + second;
        if (_operator == '-') res = first - second;
        if (_operator == '×') res = first * second;
        if (_operator == '÷') res = second != 0 ? first / second : 0;
        _calcDisplay = res.toString();
        _operator = null;
      } else {
        _calcDisplay = _calcDisplay == '0' ? key : '$_calcDisplay$key';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: IOSColors.lightBackground,
      appBar: AppBar(
        backgroundColor: IOSColors.white,
        foregroundColor: IOSColors.black,
        title: Text(widget.appName, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: widget.appName == 'Calculator'
            ? _buildCalculator()
            : widget.appName == 'Settings'
                ? _buildSettings()
                : _buildGenericSystemApp(),
      ),
    );
  }

  Widget _buildCalculator() {
    final rows = [
      ['7', '8', '9', '÷'],
      ['4', '5', '6', '×'],
      ['1', '2', '3', '-'],
      ['C', '0', '=', '+'],
    ];
    return Column(
      children: [
        Expanded(
          child: Container(
            alignment: Alignment.bottomRight,
            padding: const EdgeInsets.all(20),
            child: Text(
              _calcDisplay,
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w300, color: IOSColors.black),
            ),
          ),
        ),
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: r.map((k) {
                return SizedBox(
                  width: 72,
                  height: 72,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ['+', '-', '×', '÷', '='].contains(k)
                          ? IOSColors.blue
                          : IOSColors.white,
                      foregroundColor: ['+', '-', '×', '÷', '='].contains(k)
                          ? IOSColors.white
                          : IOSColors.black,
                      shape: const CircleBorder(),
                    ),
                    onPressed: () => _pressCalc(k),
                    child: Text(k, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildSettings() {
    return ListView(
      children: [
        TextField(
          controller: _nameCtrl,
          decoration: const InputDecoration(labelText: 'User Name', filled: true, fillColor: IOSColors.white),
          onChanged: widget.onNameChanged,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _pinCtrl,
          keyboardType: TextInputType.number,
          maxLength: 4,
          decoration: const InputDecoration(labelText: '4-Digit PIN', filled: true, fillColor: IOSColors.white),
          onChanged: (v) {
            if (v.length == 4) widget.onPinChanged(v);
          },
        ),
        const SizedBox(height: 16),
        const Text('iOS Wallpapers', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        const SizedBox(height: 10),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: widget.wallpapers.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, idx) {
              final url = widget.wallpapers[idx];
              final selected = url == widget.selectedWallpaper;
              return GestureDetector(
                onTap: () => widget.onWallpaperChanged(url),
                child: Container(
                  width: 72,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? IOSColors.blue : Colors.transparent,
                      width: 3,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(color: IOSColors.blue.withOpacity(0.25)),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGenericSystemApp() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: IOSColors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(CupertinoIcons.app_badge, size: 48, color: IOSColors.blue),
          const SizedBox(height: 12),
          Text(
            widget.appName,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            widget.currentUserName,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
