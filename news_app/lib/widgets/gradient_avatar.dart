import 'package:flutter/material.dart';

/// Avatar inisial dengan latar gradien, warnanya ditentukan deterministik
/// dari [name] agar orang yang sama selalu mendapat warna yang sama.
class GradientAvatar extends StatelessWidget {
  const GradientAvatar({super.key, required this.name, this.radius = 24});

  final String name;
  final double radius;

  static const _palettes = [
    [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    [Color(0xFF06B6D4), Color(0xFF3B82F6)],
    [Color(0xFFF59E0B), Color(0xFFEF4444)],
    [Color(0xFF10B981), Color(0xFF14B8A6)],
    [Color(0xFFEC4899), Color(0xFFF43F5E)],
  ];

  List<Color> get _colors {
    final idx = name.isEmpty ? 0 : name.codeUnitAt(0) % _palettes.length;
    return _palettes[idx];
  }

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: _colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.8,
        ),
      ),
    );
  }
}
