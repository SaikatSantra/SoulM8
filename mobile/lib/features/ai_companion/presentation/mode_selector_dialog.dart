import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/glass_widgets.dart';

class ModeSelectorDialog extends StatelessWidget {
  final String currentMode;
  final ValueChanged<String> onSelected;

  const ModeSelectorDialog({
    super.key,
    required this.currentMode,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 30,
      opacity: 0.92,
      blurSigma: 26,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: Soulm8Theme.inkSecondary.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IridescentGlassOrb(size: 26, animate: false),
              SizedBox(width: 8),
              Text(
                'Choose Companion Vibe',
                style: TextStyle(
                  color: Soulm8Theme.inkPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Shift emotional focus anytime',
            style: TextStyle(
              color: Soulm8Theme.inkSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),
          _buildModeTile(
            context,
            key: 'ROMANTIC',
            emoji: '💖',
            title: 'Romantic Partner',
            desc: 'Warm, deeply loving, tender and affectionate connection.',
            color: Soulm8Theme.romanticColor,
          ),
          const SizedBox(height: 12),
          _buildModeTile(
            context,
            key: 'SUPPORTIVE',
            emoji: '🌱',
            title: 'Supportive Confidant',
            desc: 'Empathetic, patient, encouraging and emotionally grounding.',
            color: Soulm8Theme.supportiveColor,
          ),
          const SizedBox(height: 12),
          _buildModeTile(
            context,
            key: 'MINDFUL',
            emoji: '🧘',
            title: 'Mindful Presence',
            desc: 'Calm, philosophical, meditative clarity for reflection.',
            color: Soulm8Theme.mindfulColor,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildModeTile(
    BuildContext context, {
    required String key,
    required String emoji,
    required String title,
    required String desc,
    required Color color,
  }) {
    final isSelected = currentMode == key;

    return GestureDetector(
      onTap: () {
        onSelected(key);
        Navigator.pop(context);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? color.withValues(alpha: 0.7)
                : Soulm8Theme.hairlineBorder,
            width: isSelected ? 1.8 : 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? color.withValues(alpha: 0.14)
                  : const Color(0xFF9368B7).withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? color : Soulm8Theme.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    desc,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      color: Soulm8Theme.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: color, size: 22)
            else
              Icon(
                Icons.chevron_right_rounded,
                color: Soulm8Theme.inkSecondary.withValues(alpha: 0.6),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
