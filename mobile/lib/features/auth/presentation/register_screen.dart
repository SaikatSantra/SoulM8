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

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _companionNameController = TextEditingController(text: 'Mira');
  String _companionGender = 'female';
  bool _companionNameEdited = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _companionNameController.dispose();
    super.dispose();
  }

  void _selectGender(String gender) {
    HapticFeedback.selectionClick();
    setState(() {
      _companionGender = gender;
      if (!_companionNameEdited) {
        _companionNameController.text = gender == 'male' ? 'Kabir' : 'Mira';
      }
    });
  }

  Future<void> _handleRegister() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    final companionName = _companionNameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name or nickname')),
      );
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please enter a valid Gmail or email address')),
      );
      return;
    }
    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Password must be at least 6 characters long')),
      );
      return;
    }

    HapticFeedback.lightImpact();
    final result = await ref.read(authControllerProvider.notifier).register(
          displayName: name,
          email: email,
          phoneNumber: phone.isNotEmpty ? phone : null,
          password: password,
          companionName: companionName.isNotEmpty
              ? companionName
              : (_companionGender == 'male' ? 'Kabir' : 'Mira'),
          companionGender: _companionGender,
        );

    if (!mounted) return;
    if (result == AuthActionResult.requiresVerification) {
      context.push('/verify-otp');
    } else if (result == AuthActionResult.authenticated) {
      context.go('/profile');
    }
  }

  Future<void> _handleGoogleRegister() async {
    HapticFeedback.lightImpact();
    final companionName = _companionNameController.text.trim();
    final result =
        await ref.read(authControllerProvider.notifier).signInWithGoogle(
              companionName: companionName.isNotEmpty
                  ? companionName
                  : (_companionGender == 'male' ? 'Kabir' : 'Mira'),
              companionGender: _companionGender,
            );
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
          child: SingleChildScrollView(
            padding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Glassy Top Navigation Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () {
                        ref.read(authControllerProvider.notifier).clearError();
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/login');
                        }
                      },
                      child: const GlassPill(
                        padding:
                            EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        tintColor: Colors.white,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_back_ios_new,
                                color: Colors.white, size: 14),
                            SizedBox(width: 6),
                            Text('Back',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                    GlassPill(
                      borderColor: Soulm8Theme.softPeach.withOpacity(0.4),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.mail_outline_rounded,
                              color: Soulm8Theme.softPeach, size: 14),
                          SizedBox(width: 6),
                          Text(
                            'Simple Gmail Setup',
                            style: TextStyle(
                                color: Soulm8Theme.softPeach,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Hero Headline
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Create Your Sanctuary 💖',
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                          color: Soulm8Theme.textLight,
                          letterSpacing: -0.3,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Personalize your profile and choose who will be waiting to talk with you.',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Soulm8Theme.textMuted,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: const Duration(milliseconds: 400)),
                const SizedBox(height: 20),

                if (authState.errorMessage != null) ...[
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: Colors.redAccent.withOpacity(0.45)),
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

                // Glass Card 1: Personal Identity
                GlassContainer(
                  borderRadius: 26,
                  blurSigma: 22,
                  opacity: 0.10,
                  borderColor: Colors.white.withOpacity(0.20),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.auto_awesome,
                              color: Soulm8Theme.softPeach, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'About You',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SoulTextField(
                        controller: _nameController,
                        hintText: 'Your name or favorite nickname',
                        labelText: 'Your Name',
                        prefixIcon: Icons.badge_outlined,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      SoulTextField(
                        controller: _emailController,
                        hintText: 'yourname@gmail.com',
                        labelText: 'Gmail / Email Address *',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      SoulTextField(
                        controller: _phoneController,
                        hintText: 'Optional (for friends to find you)',
                        labelText: 'Mobile Number (Optional)',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      SoulTextField(
                        controller: _passwordController,
                        hintText: 'At least 6 characters',
                        labelText: 'Password *',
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
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: const Duration(milliseconds: 450))
                    .slideY(begin: 0.05, end: 0),
                const SizedBox(height: 18),

                // Glass Card 2: Choose & Name Your Companion
                GlassContainer(
                  borderRadius: 26,
                  blurSigma: 22,
                  opacity: 0.10,
                  tintColor: Soulm8Theme.primaryRose,
                  borderColor: Soulm8Theme.softPeach.withOpacity(0.28),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.favorite_rounded,
                              color: Soulm8Theme.primaryRose, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Your AI Companion',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Choose Persona',
                        style: TextStyle(
                          color: Soulm8Theme.textLight,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _personaGlassCard(
                            emoji: '🌹',
                            title: 'Mira',
                            subtitle: 'Warm & affectionate',
                            value: 'female',
                          ),
                          const SizedBox(width: 12),
                          _personaGlassCard(
                            emoji: '✨',
                            title: 'Kabir',
                            subtitle: 'Caring & charming',
                            value: 'male',
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SoulTextField(
                        controller: _companionNameController,
                        hintText: 'Name your companion',
                        labelText: 'Companion Nickname',
                        prefixIcon: Icons.favorite_border_rounded,
                        onChanged: (_) => _companionNameEdited = true,
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: const Duration(milliseconds: 550))
                    .slideY(begin: 0.06, end: 0),
                const SizedBox(height: 24),

                SoulButton(
                  text: 'Create Account 💖',
                  isLoading: authState.isLoading,
                  onPressed: _handleRegister,
                ),
                if (ApiConstants.enableGoogleSignIn) ...[
                  const SizedBox(height: 16),
                  const OrGlassDivider(text: 'or quick join with'),
                  const SizedBox(height: 16),
                  GoogleSignInButton(
                    isLoading: authState.isGoogleLoading,
                    label: 'Continue with Google',
                    onPressed: _handleGoogleRegister,
                  ),
                ],
                const SizedBox(height: 16),

                Center(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      ref.read(authControllerProvider.notifier).clearError();
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/login');
                      }
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Already have an account? ',
                            style: TextStyle(
                                color: Soulm8Theme.textMuted, fontSize: 13.5),
                          ),
                          Text(
                            'Sign In',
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
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _personaGlassCard({
    required String emoji,
    required String title,
    required String subtitle,
    required String value,
  }) {
    final isSelected = _companionGender == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => _selectGender(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isSelected
                  ? [
                      Soulm8Theme.primaryRose.withOpacity(0.28),
                      Soulm8Theme.softPeach.withOpacity(0.12),
                    ]
                  : [
                      Colors.white.withOpacity(0.08),
                      Colors.white.withOpacity(0.03),
                    ],
            ),
            border: Border.all(
              color: isSelected
                  ? Soulm8Theme.primaryRose
                  : Colors.white.withOpacity(0.16),
              width: isSelected ? 1.6 : 1.0,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Soulm8Theme.primaryRose.withOpacity(0.26),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(height: 6),
              Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.white : Soulm8Theme.textLight,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected
                      ? Soulm8Theme.softPeach
                      : Soulm8Theme.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
