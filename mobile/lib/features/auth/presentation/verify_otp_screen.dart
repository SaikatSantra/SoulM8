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
      backgroundColor: Soulm8Theme.canvasLight,
      body: AmbientGlassBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 62,
                    height: 62,
                    child: IridescentGlassOrb(size: 62),
                  )
                      .animate()
                      .fadeIn(duration: const Duration(milliseconds: 420))
                      .scale(
                        begin: const Offset(0.85, 0.85),
                        end: const Offset(1.0, 1.0),
                        curve: Curves.easeOutBack,
                      ),
                  const SizedBox(height: 18),

                  Text(
                    isRegister ? 'Verify your account' : 'Confirm your login',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      color: Soulm8Theme.inkPrimary,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 14,
                        color: Soulm8Theme.inkSecondary,
                        height: 1.5,
                      ),
                      children: [
                        const TextSpan(
                            text: 'Enter the 6-digit verification code sent to\n'),
                        TextSpan(
                          text: maskedEmail.isNotEmpty
                              ? maskedEmail
                              : 'your email',
                          style: const TextStyle(
                            color: Soulm8Theme.primaryRose,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),

                  // Clean 6-digit OTP Boxes matching top-center reference screen
                  GlassContainer(
                    borderRadius: 28,
                    blurSigma: 22,
                    opacity: 0.84,
                    borderColor: Colors.white,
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
                              color: Colors.red.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: Colors.redAccent.withValues(alpha: 0.4)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline_rounded,
                                    color: Colors.redAccent, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    authState.errorMessage!,
                                    style: const TextStyle(
                                        color: Color(0xFFB91C1C),
                                        fontSize: 12.5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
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
                                    color: Colors.white.withValues(alpha: 0.94),
                                    border: Border.all(
                                      color: hasFocus
                                          ? Soulm8Theme.primaryRose
                                          : (isFilled
                                              ? Soulm8Theme.primaryRose
                                                  .withValues(alpha: 0.45)
                                              : Soulm8Theme.hairlineBorder),
                                      width: hasFocus ? 1.8 : 1.1,
                                    ),
                                    boxShadow: hasFocus
                                        ? [
                                            BoxShadow(
                                              color: Soulm8Theme.primaryRose
                                                  .withValues(alpha: 0.18),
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
                                        color: Soulm8Theme.inkPrimary,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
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
                          text: 'Verify Now',
                          isLoading: authState.isLoading,
                          onPressed: _handleVerify,
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              "Didn't receive code? ",
                              style: TextStyle(
                                  color: Soulm8Theme.inkSecondary,
                                  fontSize: 13),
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
                                        : 'Resend Code'),
                                style: TextStyle(
                                  color: _secondsRemaining == 0
                                      ? Soulm8Theme.primaryRose
                                      : Soulm8Theme.inkSecondary
                                          .withValues(alpha: 0.55),
                                  fontWeight: FontWeight.w700,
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
                      .slideY(begin: 0.05, end: 0),
                  const SizedBox(height: 18),

                  TextButton.icon(
                    onPressed: () {
                      ref
                          .read(authControllerProvider.notifier)
                          .clearPendingVerification();
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/login');
                      }
                    },
                    icon: const Icon(Icons.arrow_back_rounded,
                        size: 16, color: Soulm8Theme.inkPrimary),
                    label: const Text(
                      'Back to login',
                      style: TextStyle(
                        color: Soulm8Theme.inkPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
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
