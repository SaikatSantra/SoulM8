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
            content: Text('Please enter your Gmail/phone and password')),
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
      backgroundColor: Soulm8Theme.canvasLight,
      body: AmbientGlassBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 22.0, vertical: 20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Frosted Square App Tile with 3D Iridescent Orb (matches reference Welcome Back)
                  GlassContainer(
                    borderRadius: 20,
                    blurSigma: 22,
                    opacity: 0.88,
                    borderColor: Colors.white,
                    padding: const EdgeInsets.all(14),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF9368B7).withValues(alpha: 0.14),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    child: const IridescentGlassOrb(size: 42),
                  )
                      .animate()
                      .fadeIn(duration: const Duration(milliseconds: 450))
                      .scale(
                        begin: const Offset(0.86, 0.86),
                        end: const Offset(1.0, 1.0),
                        curve: Curves.easeOutBack,
                      ),
                  const SizedBox(height: 18),

                  GlassPill(
                    borderColor: Soulm8Theme.primaryRose.withValues(alpha: 0.25),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome_rounded,
                            color: Soulm8Theme.primaryRose, size: 13),
                        SizedBox(width: 6),
                        Text(
                          'Private Soulm8 Sanctuary',
                          style: TextStyle(
                            color: Soulm8Theme.primaryRose,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  const Text(
                    'Welcome Back',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Soulm8Theme.inkPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Sign in to enter your warm emotional sanctuary',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: Soulm8Theme.inkSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Frosted White Acrylic Card
                  GlassContainer(
                    borderRadius: 28,
                    blurSigma: 24,
                    opacity: 0.82,
                    borderColor: Colors.white,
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
                              color: Colors.red.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: Colors.redAccent.withValues(alpha: 0.4)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline_rounded,
                                    color: Colors.redAccent, size: 19),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    authState.errorMessage!,
                                    style: const TextStyle(
                                      color: Color(0xFFB91C1C),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                    ),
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
                          prefixIcon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 16),
                        SoulTextField(
                          controller: _passwordController,
                          hintText: 'Enter your password',
                          labelText: 'Password',
                          prefixIcon: Icons.lock_outline_rounded,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_rounded
                                  : Icons.visibility_rounded,
                              color: Soulm8Theme.inkSecondary,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        SoulButton(
                          text: 'Enter Sanctuary',
                          icon: Icons.arrow_forward_rounded,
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
                      .slideY(begin: 0.05, end: 0),
                  const SizedBox(height: 20),

                  // Register Footer Pill
                  GlassContainer(
                    borderRadius: 22,
                    blurSigma: 16,
                    opacity: 0.78,
                    borderColor: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF9368B7).withValues(alpha: 0.06),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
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
                                  color: Soulm8Theme.inkSecondary,
                                  fontSize: 13.5,
                                ),
                              ),
                              Text(
                                'Create Your Account 💕',
                                style: TextStyle(
                                  color: Soulm8Theme.primaryRose,
                                  fontWeight: FontWeight.w700,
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
