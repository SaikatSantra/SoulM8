import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../../core/widgets/soul_button.dart';
import 'auth_controller.dart';

class VerifyOtpScreen extends ConsumerStatefulWidget {
  final String? email;
  final String? maskedEmail;
  final String? purpose;

  const VerifyOtpScreen({
    super.key,
    this.email,
    this.maskedEmail,
    this.purpose,
  });

  @override
  ConsumerState<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends ConsumerState<VerifyOtpScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  Timer? _cooldownTimer;
  int _secondsRemaining = 45;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _startCooldown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_focusNodes.isNotEmpty) {
        _focusNodes[0].requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _secondsRemaining = 45);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  String get _currentOtp => _controllers.map((c) => c.text.trim()).join();

  String _resolveEmail(AuthState authState) {
    return widget.email ?? authState.pendingVerificationEmail ?? '';
  }

  String _resolveMaskedEmail(AuthState authState) {
    return widget.maskedEmail ??
        authState.pendingMaskedEmail ??
        _resolveEmail(authState);
  }

  void _onDigitChanged(int index, String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');

    // Support pasting full 6-digit code into any box
    if (digits.length > 1) {
      for (int i = 0; i < 6; i++) {
        _controllers[i].text = i < digits.length ? digits[i] : '';
      }
      final targetFocus = digits.length >= 6 ? 5 : digits.length;
      _focusNodes[targetFocus].requestFocus();
      setState(() {});
      if (digits.length >= 6) {
        _handleVerify();
      }
      return;
    }

    if (digits.isNotEmpty) {
      HapticFeedback.selectionClick();
      _controllers[index].text = digits;
      _controllers[index].selection =
          TextSelection.fromPosition(const TextPosition(offset: 1));
      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
        _handleVerify();
      }
    } else if (index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    setState(() {});
  }

  Future<void> _handleVerify() async {
    final authState = ref.read(authControllerProvider);
    final email = _resolveEmail(authState);
    final otp = _currentOtp;

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session expired. Please sign in again.')),
      );
      context.go('/login');
      return;
    }

    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter all 6 digits from your email.')),
      );
      return;
    }

    HapticFeedback.lightImpact();
    final success =
        await ref.read(authControllerProvider.notifier).verifyOtp(email, otp);

    if (success && mounted) {
      HapticFeedback.mediumImpact();
      context.go('/profile');
    }
  }

  Future<void> _handleResend() async {
    if (_secondsRemaining > 0 || _isResending) return;
    final authState = ref.read(authControllerProvider);
    final email = _resolveEmail(authState);
    if (email.isEmpty) return;

    setState(() => _isResending = true);
    final msg = await ref.read(authControllerProvider.notifier).resendOtp(email);
    if (!mounted) return;
    setState(() => _isResending = false);

    if (msg != null) {
      _startCooldown();
      for (final c in _controllers) {
        c.clear();
      }
      _focusNodes[0].requestFocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Soulm8Theme.primaryRose,
          content: Text(msg, style: const TextStyle(color: Colors.white)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final maskedEmail = _resolveMaskedEmail(authState);
    final purpose = widget.purpose ?? authState.pendingPurpose ?? 'LOGIN';
    final isRegister = purpose == 'REGISTER';

    return Scaffold(
      backgroundColor: Soulm8Theme.deepPlum,
      body: AmbientGlassBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Top Back Pill Row
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () {
                        ref
                            .read(authControllerProvider.notifier)
                            .clearPendingVerification();
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/login');
                        }
                      },
                      child: const GlassPill(
                        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        tintColor: Colors.white,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_back_ios_new,
                                color: Colors.white70, size: 14),
                            SizedBox(width: 6),
                            Text(
                              'Change Account',
                              style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Glowing Glassy Mail Emblem
                  GlassContainer(
                    borderRadius: 999,
                    blurSigma: 20,
                    opacity: 0.14,
                    tintColor: Soulm8Theme.primaryRose,
                    borderColor: Soulm8Theme.softPeach.withOpacity(0.45),
                    padding: const EdgeInsets.all(22),
                    boxShadow: [
                      BoxShadow(
                        color: Soulm8Theme.primaryRose.withOpacity(0.35),
                        blurRadius: 30,
                        spreadRadius: 2,
                      ),
                    ],
                    child: Text(
                      isRegister ? '💌' : '🔐',
                      style: const TextStyle(fontSize: 40),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: const Duration(milliseconds: 450))
                      .scale(
                        begin: const Offset(0.85, 0.85),
                        end: const Offset(1.0, 1.0),
                        curve: Curves.easeOutBack,
                      ),
                  const SizedBox(height: 22),

                  Text(
                    isRegister ? 'Verify Your Email ✨' : 'Confirm Your Login 💕',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: Soulm8Theme.textLight,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 14,
                        color: Soulm8Theme.textMuted,
                        height: 1.5,
                      ),
                      children: [
                        const TextSpan(
                            text: 'We sent a 6-digit verification code to\n'),
                        TextSpan(
                          text: maskedEmail.isNotEmpty
                              ? maskedEmail
                              : 'your email',
                          style: const TextStyle(
                            color: Soulm8Theme.softPeach,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Main Frosted Glass Card
                  GlassContainer(
                    borderRadius: 28,
                    blurSigma: 22,
                    opacity: 0.10,
                    borderColor: Colors.white.withOpacity(0.22),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 24),
                    child: Column(
                      children: [
                        if (authState.errorMessage != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 11),
                            margin: const EdgeInsets.only(bottom: 18),
                            decoration: BoxDecoration(
                              color: Colors.redAccent.withOpacity(0.16),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: Colors.redAccent.withOpacity(0.45)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline,
                                    color: Colors.redAccent, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    authState.errorMessage!,
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 12.5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        // 6 Individual Glassy OTP Boxes
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(6, (idx) {
                            final isFilled = _controllers[idx].text.isNotEmpty;
                            final hasFocus = _focusNodes[idx].hasFocus;
                            return Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  height: 58,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: isFilled || hasFocus
                                          ? [
                                              Soulm8Theme.primaryRose
                                                  .withOpacity(0.22),
                                              Colors.white.withOpacity(0.10),
                                            ]
                                          : [
                                              Colors.white.withOpacity(0.11),
                                              Colors.white.withOpacity(0.04),
                                            ],
                                    ),
                                    border: Border.all(
                                      color: hasFocus
                                          ? Soulm8Theme.primaryRose
                                          : (isFilled
                                              ? Soulm8Theme.softPeach
                                                  .withOpacity(0.65)
                                              : Colors.white.withOpacity(0.22)),
                                      width: hasFocus ? 1.8 : 1.2,
                                    ),
                                    boxShadow: hasFocus
                                        ? [
                                            BoxShadow(
                                              color: Soulm8Theme.primaryRose
                                                  .withOpacity(0.28),
                                              blurRadius: 12,
                                            ),
                                          ]
                                        : [],
                                  ),
                                  child: Center(
                                    child: TextField(
                                      controller: _controllers[idx],
                                      focusNode: _focusNodes[idx],
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      maxLength: idx == 0 ? 6 : 1,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      decoration: const InputDecoration(
                                        counterText: '',
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                      onChanged: (val) =>
                                          _onDigitChanged(idx, val),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 24),

                        SoulButton(
                          text: 'Verify & Enter Sanctuary',
                          icon: Icons.verified_user_rounded,
                          isLoading: authState.isLoading,
                          onPressed: _handleVerify,
                        ),
                        const SizedBox(height: 18),

                        // Resend Cooldown Control
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              "Didn't receive code? ",
                              style: TextStyle(
                                  color: Soulm8Theme.textMuted, fontSize: 13),
                            ),
                            GestureDetector(
                              onTap: _secondsRemaining == 0 && !_isResending
                                  ? _handleResend
                                  : null,
                              child: Text(
                                _isResending
                                    ? 'Sending...'
                                    : (_secondsRemaining > 0
                                        ? 'Resend in ${_secondsRemaining}s'
                                        : 'Resend Code ✨'),
                                style: TextStyle(
                                  color: _secondsRemaining == 0
                                      ? Soulm8Theme.softPeach
                                      : Colors.white38,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: const Duration(milliseconds: 500))
                      .slideY(begin: 0.06, end: 0),
                  const SizedBox(height: 20),

                  const GlassPill(
                    tintColor: Colors.white,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.mark_email_read_outlined,
                            color: Soulm8Theme.lavenderWhisper, size: 15),
                        SizedBox(width: 8),
                        Text(
                          'Check Inbox or Spam folder • Expires in 10 mins',
                          style: TextStyle(
                              color: Soulm8Theme.textMuted, fontSize: 11.5),
                        ),
                      ],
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
