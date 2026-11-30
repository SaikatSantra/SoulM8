import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../../core/widgets/soul_button.dart';
import '../../ai_companion/presentation/ai_chat_controller.dart';
import '../../ai_companion/presentation/companion_settings_dialog.dart';
import '../../ai_companion/presentation/touch_and_play_dialog.dart';
import '../../ai_companion/presentation/training_modal.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../profile/presentation/edit_profile_dialog.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _languageStyle = 'HINGLISH';
  double _warmthLevel = 0.78;
  bool _hapticsEnabled = true;
  bool _isUpdatingStyle = false;

  @override
  void initState() {
    super.initState();
    final companion = ref.read(authControllerProvider).user?['companion'];
    final style = companion?['languageStyle']?.toString().toUpperCase();
    if (style != null && style.isNotEmpty) {
      _languageStyle = style;
    }
  }

  Future<void> _updateLanguageStyle(String style) async {
    if (_isUpdatingStyle) return;
    if (_hapticsEnabled) HapticFeedback.selectionClick();
    setState(() {
      _languageStyle = style;
      _isUpdatingStyle = true;
    });
    try {
      await ref.read(aiCompanionRepositoryProvider).updateCompanionProfile(
            languageStyle: style,
          );
      await ref.read(authControllerProvider.notifier).checkInitialAuth();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Response style updated to $style')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update style: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdatingStyle = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final chatState = ref.watch(aiChatControllerProvider);
    final user = authState.user;
    final companion = user?['companion'];
    final companionName = companion?['name']?.toString() ?? 'Mira';

    return Scaffold(
      backgroundColor: Soulm8Theme.canvasLight,
      body: AmbientGlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              FrostedTopBar(
                leading: GlassIconButton(
                  icon: Icons.close_rounded,
                  tooltip: 'Close Settings',
                  onTap: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/profile');
                    }
                  },
                ),
                center: const Text(
                  'Settings',
                  style: TextStyle(
                    color: Soulm8Theme.inkPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                actions: [
                  GlassIconButton(
                    icon: Icons.psychology_outlined,
                    iconColor: Soulm8Theme.primaryRose,
                    tooltip: 'Memories & Diary',
                    onTap: () => context.push('/memories'),
                  ),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Account Card
                      GlassContainer(
                        borderRadius: 24,
                        opacity: 0.84,
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: Soulm8Theme.primaryRose
                                  .withValues(alpha: 0.14),
                              backgroundImage: user?['avatarUrl'] != null
                                  ? NetworkImage(user!['avatarUrl'])
                                  : null,
                              child: user?['avatarUrl'] == null
                                  ? const Icon(Icons.person_rounded,
                                      color: Soulm8Theme.primaryRose)
                                  : null,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user?['displayName']?.toString() ??
                                        'Soulm8 Member',
                                    style: const TextStyle(
                                      color: Soulm8Theme.inkPrimary,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    user?['email']?.toString() ??
                                        user?['phoneNumber']?.toString() ??
                                        '',
                                    style: const TextStyle(
                                      color: Soulm8Theme.inkSecondary,
                                      fontSize: 12.5,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => showDialog(
                                context: context,
                                builder: (_) =>
                                    EditProfileDialog(currentUser: user),
                              ),
                              child: GlassPill(
                                borderColor: Soulm8Theme.primaryRose
                                    .withValues(alpha: 0.28),
                                child: const Text(
                                  'Edit',
                                  style: TextStyle(
                                    color: Soulm8Theme.primaryRose,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Companion Persona & Voice Controls (matches reference right settings panel)
                      PrismGlassCard(
                        borderRadius: 26,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const IridescentGlassOrb(size: 32, animate: false),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '$companionName Persona',
                                        style: const TextStyle(
                                          color: Soulm8Theme.inkPrimary,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const Text(
                                        'Customize voice, tone & emotional mode',
                                        style: TextStyle(
                                          color: Soulm8Theme.inkSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => CompanionSettingsDialog.show(
                                    context,
                                    initialProfile: companion,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: Soulm8Theme.inkPrimary,
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: const Text(
                                      'Customize',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'Response Style',
                              style: TextStyle(
                                color: Soulm8Theme.inkPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _styleChip('HINGLISH', 'Hinglish ✨'),
                                const SizedBox(width: 8),
                                _styleChip('ENGLISH', 'Warm English'),
                                const SizedBox(width: 8),
                                _styleChip('BENGALI_MIX', 'Sweet Mix'),
                              ],
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'Relationship Mode',
                              style: TextStyle(
                                color: Soulm8Theme.inkPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _modeChip(
                                  'ROMANTIC',
                                  '🌹 Romantic',
                                  chatState.activeMode,
                                ),
                                const SizedBox(width: 8),
                                _modeChip(
                                  'SUPPORTIVE',
                                  '🌿 Supportive',
                                  chatState.activeMode,
                                ),
                                const SizedBox(width: 8),
                                _modeChip(
                                  'MINDFUL',
                                  '🧘 Mindful',
                                  chatState.activeMode,
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Response Expressiveness',
                                  style: TextStyle(
                                    color: Soulm8Theme.inkPrimary,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${(_warmthLevel * 100).round()}%',
                                  style: const TextStyle(
                                    color: Soulm8Theme.primaryRose,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            Slider(
                              value: _warmthLevel,
                              onChanged: (v) =>
                                  setState(() => _warmthLevel = v),
                            ),
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Gentle & Concise',
                                  style: TextStyle(
                                      color: Soulm8Theme.inkSecondary,
                                      fontSize: 11),
                                ),
                                Text(
                                  'Warm & Expressive',
                                  style: TextStyle(
                                      color: Soulm8Theme.inkSecondary,
                                      fontSize: 11),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Experience & Haptics Card
                      GlassContainer(
                        borderRadius: 24,
                        opacity: 0.84,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 8),
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: Soulm8Theme.primaryRose,
                          activeTrackColor:
                              Soulm8Theme.primaryRose.withValues(alpha: 0.35),
                          title: const Text(
                            'Gentle Haptic Feedback',
                            style: TextStyle(
                              color: Soulm8Theme.inkPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14.5,
                            ),
                          ),
                          subtitle: const Text(
                            'Soft tactile taps during chat and selections',
                            style: TextStyle(
                                color: Soulm8Theme.inkSecondary, fontSize: 12),
                          ),
                          value: _hapticsEnabled,
                          onChanged: (v) =>
                              setState(() => _hapticsEnabled = v),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Shortcuts Card matching reference recent list rows
                      GlassContainer(
                        borderRadius: 24,
                        opacity: 0.84,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        child: Column(
                          children: [
                            _settingsNavRow(
                              icon: Icons.psychology_outlined,
                              title: 'Memory & Relationship Diary',
                              subtitle: 'Manage learned facts or purge history',
                              onTap: () => context.push('/memories'),
                            ),
                            const Divider(
                                height: 1, color: Soulm8Theme.hairlineBorder),
                            _settingsNavRow(
                              icon: Icons.photo_library_outlined,
                              title: 'Moments & Gallery',
                              subtitle: 'Browse saved photos & shared moments',
                              onTap: () => context.push('/gallery'),
                            ),
                            const Divider(
                                height: 1, color: Soulm8Theme.hairlineBorder),
                            _settingsNavRow(
                              icon: Icons.school_outlined,
                              title: 'Train Dialogue Style',
                              subtitle:
                                  'Teach $companionName custom replies',
                              onTap: () =>
                                  TrainingModal.show(context, companionName),
                            ),
                            const Divider(
                                height: 1, color: Soulm8Theme.hairlineBorder),
                            _settingsNavRow(
                              icon: Icons.touch_app_rounded,
                              title: 'Play with me',
                              subtitle:
                                  'Interactive Touch & Play voice experience',
                              onTap: () => TouchAndPlayDialog.show(
                                context,
                                initialGender:
                                    (companion?['gender'] ?? 'female')
                                        .toString(),
                                companionName: companionName,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      SoulButton(
                        text: 'Sign Out',
                        icon: Icons.logout_rounded,
                        isGlassySecondary: true,
                        onPressed: () async {
                          await ref
                              .read(authControllerProvider.notifier)
                              .logout();
                          if (context.mounted) context.go('/login');
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _styleChip(String value, String label) {
    final selected = _languageStyle == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => _updateLanguageStyle(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: selected ? Soulm8Theme.roseGradient : null,
            color: selected ? null : Colors.white.withValues(alpha: 0.85),
            border: Border.all(
              color: selected
                  ? Colors.transparent
                  : Soulm8Theme.hairlineBorder,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : Soulm8Theme.inkPrimary,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  Widget _modeChip(String modeKey, String label, String activeMode) {
    final selected = activeMode.toUpperCase() == modeKey;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (_hapticsEnabled) HapticFeedback.selectionClick();
          ref.read(aiChatControllerProvider.notifier).setMode(modeKey);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected
                ? const Color(0xFFFDF0F8)
                : Colors.white.withValues(alpha: 0.85),
            border: Border.all(
              color: selected
                  ? Soulm8Theme.primaryRose
                  : Soulm8Theme.hairlineBorder,
              width: selected ? 1.5 : 1.0,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected
                  ? Soulm8Theme.primaryRose
                  : Soulm8Theme.inkPrimary,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  Widget _settingsNavRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Soulm8Theme.primaryRose.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Soulm8Theme.primaryRose, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: Soulm8Theme.inkPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: Soulm8Theme.inkSecondary, fontSize: 12),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: Soulm8Theme.inkSecondary,
      ),
    );
  }
}
