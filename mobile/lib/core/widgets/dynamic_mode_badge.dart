import 'dart:ui';
import 'package:flutter/material.dart';
import '../../app/theme.dart';

class DynamicModeBadge extends StatelessWidget {
  final String mode; // 'ROMANTIC', 'SUPPORTIVE', 'MINDFUL'
  final VoidCallback? onTap;

  const DynamicModeBadge({
    super.key,
    required this.mode,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color badgeColor;
    String emoji;
    String label;

    switch (mode.toUpperCase()) {
      case 'SUPPORTIVE':
        badgeColor = Soulm8Theme.supportiveColor;
        emoji = '🌿';
        label = 'Supportive';
        break;
      case 'MINDFUL':
        badgeColor = Soulm8Theme.mindfulColor;
        emoji = '🧘';
        label = 'Mindful';
        break;
      case 'ROMANTIC':
      default:
        badgeColor = Soulm8Theme.romanticColor;
        emoji = '🌹';
        label = 'Romantic';
        break;
    }

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withValues(alpha: 0.90),
                  badgeColor.withValues(alpha: 0.14),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                  color: badgeColor.withValues(alpha: 0.45), width: 1.1),
              boxShadow: [
                BoxShadow(
                  color: badgeColor.withValues(alpha: 0.14),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 13)),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    color: badgeColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 2),
                  Icon(Icons.keyboard_arrow_down_rounded,
                      size: 16, color: badgeColor),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
