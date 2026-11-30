import 'dart:ui';
import 'package:flutter/material.dart';
import '../../app/theme.dart';

class SoulButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final LinearGradient? gradient;
  final bool isGlassySecondary;

  const SoulButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.gradient,
    this.isGlassySecondary = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null;

    if (isGlassySecondary) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withValues(alpha: 0.88),
                  Colors.white.withValues(alpha: 0.72),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: Soulm8Theme.hairlineBorder,
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF9368B7).withValues(alpha: 0.08),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(28),
                onTap: isLoading ? null : onPressed,
                child: Center(
                  child: _buildChildContent(isSecondary: true),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        gradient: isDisabled ? null : (gradient ?? Soulm8Theme.roseGradient),
        color: isDisabled ? const Color(0xFFE5DFEE) : null,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDisabled
              ? const Color(0xFFD9D0E5)
              : Colors.white.withValues(alpha: 0.45),
          width: 1.2,
        ),
        boxShadow: isDisabled
            ? []
            : [
                BoxShadow(
                  color: Soulm8Theme.primaryRose.withValues(alpha: 0.34),
                  blurRadius: 20,
                  spreadRadius: 0,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: isLoading ? null : onPressed,
          child: Stack(
            children: [
              if (!isDisabled)
                Positioned(
                  top: 2,
                  left: 26,
                  right: 26,
                  child: Container(
                    height: 1.5,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.white.withValues(alpha: 0.55),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              Center(child: _buildChildContent(isSecondary: false)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChildContent({required bool isSecondary}) {
    final fgColor = isSecondary ? Soulm8Theme.inkPrimary : Colors.white;
    if (isLoading) {
      return SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          color: fgColor,
          strokeWidth: 2.4,
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, color: fgColor, size: 19),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fgColor,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ],
    );
  }
}
