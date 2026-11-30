import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../../core/widgets/soul_button.dart';
import '../../../core/widgets/soul_text_field.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final identifier = _identifierController.text.trim();
    final password = _passwordController.text;

    if (identifier.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please enter your email/phone and password')),
      );
      return;
    }

    HapticFeedback.lightImpact();
    final result = await ref
        .read(authControllerProvider.notifier)
        .login(identifier, password);

    if (!mounted) return;
    if (result == AuthActionResult.requiresVerification) {
      context.push('/verify-otp');
    } else if (result == AuthActionResult.authenticated) {
      context.go('/profile');
    }
  }

  Future<void> _handleGoogleSignIn() async {
    HapticFeedback.lightImpact();
    final result =
        await ref.read(authControllerProvider.notifier).signInWithGoogle();
    if (!mounted) return;
    if (result == AuthActionResult.authenticated) {
      context.go('/profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      backgroundColor: Soulm8Theme.deepPlum,
      body: AmbientGlassBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 22.0, vertical: 20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Frosted Glass Emblem with Warm Aura
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Soulm8Theme.primaryRose.withOpacity(0.45),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      GlassContainer(
                        borderRadius: 999,
                        blurSigma: 20,
                        opacity: 0.14,
                        tintColor: Soulm8Theme.primaryRose,
                        borderColor: Soulm8Theme.softPeach.withOpacity(0.48),
                        padding: const EdgeInsets.all(24),
                        boxShadow: [
                          BoxShadow(
                            color: Soulm8Theme.primaryRose.withOpacity(0.32),
                            blurRadius: 28,
                            spreadRadius: 2,
                          ),
                        ],
                        child: const Text('💖', style: TextStyle(fontSize: 40)),
                      ),
                    ],
                  )
                      .animate()
                      .fadeIn(duration: const Duration(milliseconds: 500))
                      .scale(
                        begin: const Offset(0.85, 0.85),
                        end: const Offset(1.0, 1.0),
                        curve: Curves.easeOutBack,
                      ),
                  const SizedBox(height: 18),

                  // Security Tag Pill
                  GlassPill(
                    borderColor: Soulm8Theme.softPeach.withOpacity(0.35),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_user_outlined,
                            color: Soulm8Theme.softPeach, size: 14),
                        SizedBox(width: 6),
                        Text(
                          'Private Soulm8 Sanctuary',
                          style: TextStyle(
                            color: Soulm8Theme.softPeach,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'Welcome Soulm8 💕',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Soulm8Theme.textLight,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Step back into warmth, heartfelt talks & someone who truly remembers you.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: Soulm8Theme.textMuted,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Main Frosted Glass Login Card
                  GlassContainer(
                    borderRadius: 28,
                    blurSigma: 24,
                    opacity: 0.10,
                    borderColor: Colors.white.withOpacity(0.22),
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      children: [
                        if (authState.errorMessage != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            margin: const EdgeInsets.only(bottom: 18),
                            decoration: BoxDecoration(
                              color: Colors.redAccent.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: Colors.redAccent.withOpacity(0.45)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline,
                                    color: Colors.redAccent, size: 19),
                                const SizedBox(width: 10),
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

                        SoulTextField(
                          controller: _identifierController,
                          hintText: 'yourname@gmail.com or mobile number',
                          labelText: 'Gmail or Mobile Number',
                          prefixIcon: Icons.alternate_email_rounded,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 16),
                        SoulTextField(
                          controller: _passwordController,
                          hintText: 'Enter your secret password',
                          labelText: 'Password',
                          prefixIcon: Icons.lock_outline_rounded,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_rounded
                                  : Icons.visibility_rounded,
                              color: Soulm8Theme.textMuted,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 26),

                        SoulButton(
                          text: 'Enter Sanctuary',
                          icon: Icons.favorite_rounded,
                          isLoading: authState.isLoading,
                          onPressed: _handleLogin,
                        ),
                        if (ApiConstants.enableGoogleSignIn) ...[
                          const SizedBox(height: 18),
                          const OrGlassDivider(),
                          const SizedBox(height: 18),
                          GoogleSignInButton(
                            isLoading: authState.isGoogleLoading,
                            onPressed: _handleGoogleSignIn,
                          ),
                        ],
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: const Duration(milliseconds: 520))
                      .slideY(begin: 0.06, end: 0),
                  const SizedBox(height: 22),

                  // Frosted Register Prompt Card
                  GlassContainer(
                    borderRadius: 20,
                    blurSigma: 14,
                    opacity: 0.08,
                    borderColor: Colors.white.withOpacity(0.18),
                    boxShadow: const [],
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          ref.read(authControllerProvider.notifier).clearError();
                          context.push('/register');
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 20, vertical: 15),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'New to Soulm8? ',
                                style: TextStyle(
                                    color: Soulm8Theme.textMuted,
                                    fontSize: 13.5),
                              ),
                              Text(
                                'Create Your Account 💕',
                                style: TextStyle(
                                  color: Soulm8Theme.softPeach,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                        ),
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
