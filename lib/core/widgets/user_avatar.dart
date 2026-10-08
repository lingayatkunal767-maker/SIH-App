import 'package:flutter/material.dart';

/// A fully offline avatar widget that renders the user's initials
/// inside a colored circle. Replaces network-based ui-avatars.com calls.
class UserAvatar extends StatelessWidget {
  final String name;
  final double size;
  final double borderWidth;
  final Color borderColor;
  final double fontSize;

  const UserAvatar({
    super.key,
    required this.name,
    this.size = 40,
    this.borderWidth = 2,
    this.borderColor = const Color(0xFFE0D6C8),
    this.fontSize = 0, // 0 = auto (size * 0.38)
  });

  /// Extracts up to 2 initials from a name string.
  String _initials() {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Deterministically picks a background color from the name.
  Color _bgColor() {
    const palette = [
      Color(0xFF5C6BC0), // Indigo
      Color(0xFF26A69A), // Teal
      Color(0xFFEF5350), // Red
      Color(0xFF42A5F5), // Blue
      Color(0xFFAB47BC), // Purple
      Color(0xFFFF7043), // Deep Orange
      Color(0xFF66BB6A), // Green
      Color(0xFFEC407A), // Pink
      Color(0xFF8D6E63), // Brown
      Color(0xFF29B6F6), // Light Blue
    ];
    final hash = name.codeUnits.fold(0, (prev, c) => prev + c);
    return palette[hash % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final resolvedFontSize = fontSize > 0 ? fontSize : size * 0.38;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _bgColor(),
        border: borderWidth > 0
            ? Border.all(color: borderColor, width: borderWidth)
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        _initials(),
        style: TextStyle(
          color: Colors.white,
          fontSize: resolvedFontSize,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
