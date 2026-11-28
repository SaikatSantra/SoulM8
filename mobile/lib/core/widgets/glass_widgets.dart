import 'dart:ui';
import 'package:flutter/material.dart';
import '../../app/theme.dart';

/// Ambient glowing aurora background canvas tailored for frosted glassmorphic UI.
class AmbientGlassBackground extends StatelessWidget {
  final Widget child;
  final bool showTopOrb;
  final bool showBottomOrb;

  const AmbientGlassBackground({
    super.key,
    required this.child,
    this.showTopOrb = true,
    this.showBottomOrb = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0A0412), Color(0xFF170929), Color(0xFF0D0516)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (showTopOrb) ...[
            // Top-right warm crimson rose orb
            Positioned(
              top: -90,
              right: -70,
              child: IgnorePointer(
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Soulm8Theme.primaryRose.withOpacity(0.32),
                        Soulm8Theme.sensualCrimson.withOpacity(0.10),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Top-left soft lavender glow
            Positioned(
              top: 60,
              left: -110,
              child: IgnorePointer(
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Soulm8Theme.lavenderWhisper.withOpacity(0.22),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (showBottomOrb) ...[
            // Bottom-left peach twilight orb
            Positioned(
              bottom: -100,
              left: -60,
              child: IgnorePointer(
                child: Container(
                  width: 310,
                  height: 310,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Soulm8Theme.softPeach.withOpacity(0.22),
                        Soulm8Theme.primaryRose.withOpacity(0.08),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Bottom-right violet orb
            Positioned(
              bottom: 80,
              right: -90,
              child: IgnorePointer(
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF7C3AED).withOpacity(0.18),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
          child,
        ],
      ),
    );
  }
}

/// Real frosted glass container using BackdropFilter + translucent gradient + crystalline rim.
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? tintColor;
  final Color? borderColor;
  final double borderWidth;
  final double opacity;
  final List<BoxShadow>? boxShadow;

  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.blurSigma = 18,
    this.padding,
    this.margin,
    this.tintColor,
    this.borderColor,
    this.borderWidth = 1.2,
    this.opacity = 0.09,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    final baseTint = tintColor ?? Colors.white;
    final edgeColor = borderColor ?? Colors.white.withOpacity(0.20);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: boxShadow ??
            [
              BoxShadow(
                color: Colors.black.withOpacity(0.28),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  baseTint.withOpacity(opacity + 0.04),
                  baseTint.withOpacity(opacity * 0.45),
                ],
              ),
              border: Border.all(
                color: edgeColor,
                width: borderWidth,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Compact frosted glass pill badge for security indicators and tags.
class GlassPill extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? tintColor;

  const GlassPill({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
    this.borderColor,
    this.tintColor,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 999,
      blurSigma: 12,
      opacity: 0.08,
      tintColor: tintColor ?? Soulm8Theme.primaryRose,
      borderColor: borderColor ?? Colors.white.withOpacity(0.22),
      borderWidth: 1.0,
      boxShadow: const [],
      padding: padding,
      child: child,
    );
  }
}
