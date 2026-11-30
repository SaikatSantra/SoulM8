import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../app/theme.dart';

/// Soft pearlescent studio-glass backdrop matching the pastel lavender-blush-sky reference.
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
          colors: [
            Color(0xFFF6F2FC),
            Color(0xFFFDF8FC),
            Color(0xFFFBEEF5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (showTopOrb) ...[
            // Top-left dreamy orchid-lavender mist
            Positioned(
              top: -90,
              left: -80,
              child: IgnorePointer(
                child: Container(
                  width: 310,
                  height: 310,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFB57BFF).withValues(alpha: 0.24),
                        const Color(0xFFE0B8FF).withValues(alpha: 0.08),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Top-right warm rose-blush halo
            Positioned(
              top: -60,
              right: -90,
              child: IgnorePointer(
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFF9A8D4).withValues(alpha: 0.28),
                        const Color(0xFFFBCFE8).withValues(alpha: 0.10),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (showBottomOrb) ...[
            // Bottom-left soft sakura pink mist
            Positioned(
              bottom: -100,
              left: -60,
              child: IgnorePointer(
                child: Container(
                  width: 320,
                  height: 320,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFF472B6).withValues(alpha: 0.16),
                        const Color(0xFFFDE68A).withValues(alpha: 0.08),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Bottom-right icy aqua-cyan halo
            Positioned(
              bottom: 40,
              right: -95,
              child: IgnorePointer(
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF67E8F9).withValues(alpha: 0.20),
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

/// Frosted white translucent acrylic container with crystalline edge & soft shadow.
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
    this.blurSigma = 20,
    this.padding,
    this.margin,
    this.tintColor,
    this.borderColor,
    this.borderWidth = 1.2,
    this.opacity = 0.78,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    final baseTint = tintColor ?? Colors.white;
    // Normalize low legacy opacities gracefully into airy light frosted white glass
    final effectiveOpacity = opacity < 0.35 ? 0.76 : opacity.clamp(0.45, 0.96);
    final edgeColor = borderColor ?? Colors.white.withValues(alpha: 0.92);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: boxShadow ??
            [
              BoxShadow(
                color: const Color(0xFF9368B7).withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: Soulm8Theme.primaryRose.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 2),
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
                  Colors.white.withValues(alpha: (effectiveOpacity + 0.10).clamp(0.0, 0.96)),
                  Color.lerp(Colors.white, baseTint, 0.14)!
                      .withValues(alpha: effectiveOpacity),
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

/// Holographic pastel prism-bordered frosted glass card for chat composers & featured heroes.
class PrismGlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const PrismGlassCard({
    super.key,
    required this.child,
    this.borderRadius = 26,
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: Soulm8Theme.prismBorderGradient,
        boxShadow: [
          BoxShadow(
            color: Soulm8Theme.primaryRose.withValues(alpha: 0.11),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Soulm8Theme.aquaGlass.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(4, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(1.8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius - 1.5),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius - 1.5),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.92),
                  const Color(0xFFFCF7FC).withValues(alpha: 0.86),
                ],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Signature 3D iridescent glass sphere (pink, orchid-violet, aqua-cyan refraction + floor reflection).
class IridescentGlassOrb extends StatefulWidget {
  final double size;
  final bool showReflection;
  final bool animate;

  const IridescentGlassOrb({
    super.key,
    this.size = 96,
    this.showReflection = false,
    this.animate = true,
  });

  @override
  State<IridescentGlassOrb> createState() => _IridescentGlassOrbState();
}

class _IridescentGlassOrbState extends State<IridescentGlassOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    if (widget.animate) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orb = AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return CustomPaint(
          size: Size.square(widget.size),
          painter: _IridescentOrbPainter(phase: _controller.value),
        );
      },
    );

    if (!widget.showReflection) return orb;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        orb,
        Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..scale(1.0, -0.26)
            ..translate(0.0, widget.size * 0.25),
          child: Opacity(
            opacity: 0.22,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 3.5, sigmaY: 3.5),
              child: CustomPaint(
                size: Size.square(widget.size * 0.88),
                painter: _IridescentOrbPainter(phase: 0.25),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _IridescentOrbPainter extends CustomPainter {
  final double phase;
  const _IridescentOrbPainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Subtle ambient aura beneath sphere
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFEC4899).withValues(alpha: 0.26),
          const Color(0xFF38BDF8).withValues(alpha: 0.14),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(center.dx, center.dy + radius * 0.16),
        radius: radius * 1.32,
      ));
    canvas.drawCircle(
      Offset(center.dx, center.dy + radius * 0.14),
      radius * 1.25,
      auraPaint,
    );

    // Base glass sphere fill (soft pastel pink -> lilac -> cyan)
    final angle = phase * math.pi * 2;
    final shiftX = math.cos(angle) * 0.18;
    final shiftY = math.sin(angle) * 0.18;

    final basePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment(-0.75 + shiftX, -0.85 + shiftY),
        end: Alignment(0.85 - shiftX, 0.90 - shiftY),
        colors: const [
          Color(0xFFFFD8EE),
          Color(0xFFF365B5),
          Color(0xFFA855F7),
          Color(0xFF4AD4F6),
          Color(0xFFA5F3FC),
        ],
        stops: const [0.0, 0.28, 0.56, 0.82, 1.0],
      ).createShader(rect);
    canvas.drawCircle(center, radius, basePaint);

    // Internal deep magenta crescent refraction
    final magentaGlow = Paint()
      ..shader = RadialGradient(
        center: Alignment(0.45 - shiftX * 0.6, -0.35 + shiftY * 0.5),
        radius: 0.72,
        colors: [
          const Color(0xFFEC4899).withValues(alpha: 0.85),
          const Color(0xFFD946EF).withValues(alpha: 0.35),
          Colors.transparent,
        ],
      ).createShader(rect);
    canvas.drawCircle(center, radius, magentaGlow);

    // Lower aqua-teal liquid glass glow
    final aquaGlow = Paint()
      ..shader = RadialGradient(
        center: Alignment(0.05 + shiftX * 0.5, 0.68),
        radius: 0.65,
        colors: [
          const Color(0xFF2DD4BF).withValues(alpha: 0.72),
          const Color(0xFF38BDF8).withValues(alpha: 0.38),
          Colors.transparent,
        ],
      ).createShader(rect);
    canvas.drawCircle(center, radius, aquaGlow);

    // Soft white specular orb top-left highlight
    final highlightPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.38, -0.45),
        radius: 0.48,
        colors: [
          Colors.white.withValues(alpha: 0.95),
          Colors.white.withValues(alpha: 0.38),
          Colors.transparent,
        ],
      ).createShader(rect);
    canvas.drawCircle(center, radius, highlightPaint);

    // Crystalline glass rim
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, size.width * 0.025)
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.95),
          const Color(0xFFF9A8D4).withValues(alpha: 0.65),
          const Color(0xFF67E8F9).withValues(alpha: 0.75),
        ],
      ).createShader(rect);
    canvas.drawCircle(center, radius - 0.8, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _IridescentOrbPainter oldDelegate) =>
      oldDelegate.phase != phase;
}

/// Circular/squircle frosted white glass icon button used across top bars.
class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final Color? iconColor;
  final double size;

  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.iconColor,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final btn = GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.84),
          border: Border.all(color: Colors.white, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF9368B7).withValues(alpha: 0.10),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: size * 0.48,
          color: iconColor ?? Soulm8Theme.inkPrimary,
        ),
      ),
    );
    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: btn);
    }
    return btn;
  }
}

/// Clean translucent top navigation header matching the reference screens.
class FrostedTopBar extends StatelessWidget {
  final Widget? leading;
  final Widget? center;
  final List<Widget> actions;

  const FrostedTopBar({
    super.key,
    this.leading,
    this.center,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          leading ?? const SizedBox(width: 40),
          Expanded(
            child: Center(
              child: center ?? const IridescentGlassOrb(size: 32, animate: false),
            ),
          ),
          if (actions.isNotEmpty)
            Row(mainAxisSize: MainAxisSize.min, children: actions)
          else
            const SizedBox(width: 40),
        ],
      ),
    );
  }
}

/// Compact frosted glass pill badge for security indicators, tags, and filter pills.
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
      blurSigma: 14,
      opacity: 0.80,
      tintColor: tintColor ?? Colors.white,
      borderColor: borderColor ?? Soulm8Theme.hairlineBorder,
      borderWidth: 1.0,
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF9368B7).withValues(alpha: 0.06),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
      padding: padding,
      child: child,
    );
  }
}

/// Delicate frosted divider between primary credentials and social auth.
class OrGlassDivider extends StatelessWidget {
  final String text;

  const OrGlassDivider({super.key, this.text = 'or continue directly'});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.transparent, Soulm8Theme.hairlineBorder],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            text,
            style: const TextStyle(
              color: Soulm8Theme.inkSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Soulm8Theme.hairlineBorder, Colors.transparent],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Frosted glassy "Continue with Google" CTA button.
class GoogleSignInButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;
  final String label;

  const GoogleSignInButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
    this.label = 'Continue with Google',
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 28,
      blurSigma: 16,
      opacity: 0.85,
      tintColor: Colors.white,
      borderColor: Soulm8Theme.hairlineBorder,
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF9368B7).withValues(alpha: 0.08),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: isLoading ? null : onPressed,
          child: SizedBox(
            height: 54,
            width: double.infinity,
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Soulm8Theme.primaryRose,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: Soulm8Theme.hairlineBorder),
                          ),
                          child: const Center(
                            child: Text(
                              'G',
                              style: TextStyle(
                                color: Color(0xFF4285F4),
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          label,
                          style: const TextStyle(
                            color: Soulm8Theme.inkPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
