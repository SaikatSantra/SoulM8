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
                  Colors.white.withOpacity(0.12),
                  Colors.white.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: Colors.white.withOpacity(0.24),
                width: 1.2,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(28),
                onTap: isLoading ? null : onPressed,
                child: Center(
                  child: _buildChildContent(),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: isDisabled
            ? null
            : (gradient ??
                const LinearGradient(
                  colors: [Color(0xFFFF0844), Color(0xFFFF2A6D), Color(0xFFFF758C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )),
        color: isDisabled ? Colors.white12 : null,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDisabled ? Colors.white10 : Colors.white.withOpacity(0.32),
          width: 1.2,
        ),
        boxShadow: isDisabled
            ? []
            : [
                BoxShadow(
                  color: Soulm8Theme.primaryRose.withOpacity(0.42),
                  blurRadius: 22,
                  spreadRadius: 1,
                  offset: const Offset(0, 7),
                ),
                BoxShadow(
                  color: Soulm8Theme.softPeach.withOpacity(0.18),
                  blurRadius: 12,
                  offset: const Offset(0, -2),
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
              // Subtle top crystalline highlight sheen
              if (!isDisabled)
                Positioned(
                  top: 2,
                  left: 24,
                  right: 24,
                  child: Container(
                    height: 1.5,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.white.withOpacity(0.45),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              Center(child: _buildChildContent()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChildContent() {
    if (isLoading) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 2.5,
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
        ],
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }
}
