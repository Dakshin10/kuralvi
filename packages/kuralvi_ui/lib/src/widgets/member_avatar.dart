import 'package:flutter/material.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_colors.dart';
import 'package:kuralvi_ui/src/tokens/kuralvi_typography.dart';

/// Circular avatar with 2-letter initials and a deterministic color from
/// [KuralviColors.avatarPalette].
class MemberAvatar extends StatelessWidget {
  const MemberAvatar({
    required this.name,
    this.size = 44,
    super.key,
  });

  final String name;
  final double size;

  static String initialsFor(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      final first = String.fromCharCode(parts.first.runes.first);
      final second = String.fromCharCode(parts[1].runes.first);
      return '$first$second'.toUpperCase();
    }
    final runes = trimmed.runes.take(2).toList();
    return String.fromCharCodes(runes).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final bg = KuralviColors.avatarColorFor(name);
    final initials = initialsFor(name);

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
      ),
      child: Text(
        initials,
        style: KuralviTypography.label.copyWith(
          color: KuralviColors.avatarInkFor(name),
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}
