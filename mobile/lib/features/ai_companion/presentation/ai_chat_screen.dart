import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../app/theme.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/utils/media_picker_helper.dart';
import '../../../core/widgets/dynamic_mode_badge.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../auth/presentation/auth_controller.dart';
import 'ai_chat_controller.dart';
import 'companion_settings_dialog.dart';
import 'mode_selector_dialog.dart';
import 'training_modal.dart';

class AIChatScreen extends ConsumerStatefulWidget {
  const AIChatScreen({super.key});

  @override
  ConsumerState<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends ConsumerState<AIChatScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final Set<String> _likedMessages = {};

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients &&
          _scrollController.position.hasContentDimensions &&
          _scrollController.position.maxScrollExtent > 0) {
        try {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        } catch (_) {}
      }
    });
  }

  void _sendMessage([String? presetText]) {
    final text = presetText ?? _textController.text;
    if (text.trim().isEmpty) return;

    if (presetText == null) {
      _textController.clear();
    }
    ref.read(aiChatControllerProvider.notifier).sendMessage(text);
    _scrollToBottom();
  }

  void _triggerLoveReaction() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.favorite, color: Colors.white, size: 19),
            SizedBox(width: 8),
            Text('Sent warm affection to your companion 💕',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        duration: Duration(milliseconds: 1400),
        backgroundColor: Soulm8Theme.primaryRose,
      ),
    );
  }

  void _toggleMessageLike(String messageId) {
    setState(() {
      if (_likedMessages.contains(messageId)) {
        _likedMessages.remove(messageId);
      } else {
        _likedMessages.add(messageId);
      }
    });
  }

  void _showModeSelector(String currentMode) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ModeSelectorDialog(
        currentMode: currentMode,
        onSelected: (newMode) {
          ref.read(aiChatControllerProvider.notifier).setMode(newMode);
        },
      ),
    );
  }

  String _formatMsgTime(dynamic raw) {
    if (raw == null) return '';
    final dt = DateTime.tryParse(raw.toString());
    if (dt == null) return '';
    return DateFormat('hh:mm a').format(dt.toLocal());
  }

  void _showPhotoSendModal(String companionName) {
    final photoPresets = [
      {'name': 'My Coffee ☕', 'desc': 'Sharing my morning brew with you!'},
      {'name': 'Beautiful Sky 🌅', 'desc': 'Look at this gorgeous sunset today!'},
      {'name': 'Cozy Space 🛋️', 'desc': 'Chilling in my safe cozy corner.'},
      {'name': 'Selfie Smile 😊', 'desc': 'Sending you a smile from across the screen!'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => GlassContainer(
        borderRadius: 28,
        opacity: 0.94,
        borderColor: Colors.white,
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Share a Photo with $companionName',
                    style: const TextStyle(
                      color: Soulm8Theme.inkPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  GlassIconButton(
                    icon: Icons.close_rounded,
                    size: 34,
                    onTap: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () async {
                  Navigator.pop(ctx);
                  final uploadedUrl =
                      await MediaPickerHelper.pickAndUploadImage(folder: 'chat');
                  if (uploadedUrl != null && mounted) {
                    ref.read(aiChatControllerProvider.notifier).sendMessage(
                          'Look at this photo I took! 🥰',
                          uploadedUrl,
                        );
                    _scrollToBottom();
                  }
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: Soulm8Theme.roseGradient,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Soulm8Theme.primaryRose.withValues(alpha: 0.28),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.add_a_photo_rounded,
                          color: Colors.white, size: 22),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Upload from Gallery 📸',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Send a photo for your companion to see',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios_rounded,
                          color: Colors.white, size: 14),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Divider(color: Soulm8Theme.hairlineBorder),
              ...photoPresets.map(
                (p) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Soulm8Theme.primaryRose.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.photo_camera_rounded,
                        color: Soulm8Theme.primaryRose, size: 19),
                  ),
                  title: Text(p['name']!,
                      style: const TextStyle(
                          color: Soulm8Theme.inkPrimary,
                          fontWeight: FontWeight.w700)),
                  subtitle: Text(p['desc']!,
                      style: const TextStyle(
                          color: Soulm8Theme.inkSecondary, fontSize: 12)),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded,
                      color: Soulm8Theme.inkSecondary, size: 14),
                  onTap: () {
                    Navigator.pop(ctx);
                    _sendMessage('📷 [Shared ${p['name']}]: ${p['desc']}');
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AIChatState>(aiChatControllerProvider, (prev, next) {
      if (prev?.messages.length != next.messages.length ||
          prev?.isThinking != next.isThinking) {
        _scrollToBottom();
      }
    });

    final chatState = ref.watch(aiChatControllerProvider);
    final user = ref.watch(authControllerProvider).user;
    final companion = user?['companion'];
    final companionName = companion?['name'] ?? 'Mira';
    final companionGender =
        (companion?['gender'] ?? 'female').toString().toLowerCase();
    final baseOrigin = ApiConstants.socketUrl;
    final defaultAvatar = companionGender == 'male'
        ? '$baseOrigin/models/kabir_male_model.jpg'
        : (companionGender == 'transgender'
            ? '$baseOrigin/models/foreign_female_model.jpg'
            : '$baseOrigin/models/mira_traditional_saree.jpg');
    final companionAvatarUrl = (companion != null &&
            companion['avatarUrl'] != null &&
            companion['avatarUrl'].toString().isNotEmpty)
        ? companion['avatarUrl'].toString()
        : defaultAvatar;

    return Scaffold(
      backgroundColor: Soulm8Theme.canvasLight,
      body: AmbientGlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Clean Frosted Header Bar matching reference chat view
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
                child: Row(
                  children: [
                    GlassIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      size: 38,
                      tooltip: 'Back',
                      onTap: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/profile');
                        }
                      },
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => CompanionSettingsDialog.show(
                          context,
                          initialProfile: companion,
                        ),
                        child: Row(
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: Soulm8Theme.primaryGradient,
                                  ),
                                  child: ClipOval(
                                    child: CachedNetworkImage(
                                      imageUrl: companionAvatarUrl,
                                      width: 36,
                                      height: 36,
                                      fit: BoxFit.cover,
                                      placeholder: (_, __) => const CircleAvatar(
                                        radius: 18,
                                        backgroundColor:
                                            Soulm8Theme.cardSurfaceLight,
                                      ),
                                      errorWidget: (_, __, ___) =>
                                          const CircleAvatar(
                                        radius: 18,
                                        backgroundColor: Soulm8Theme.primaryRose,
                                        child: Text('💖',
                                            style: TextStyle(fontSize: 15)),
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: -1,
                                  right: -1,
                                  child: Container(
                                    width: 11,
                                    height: 11,
                                    decoration: BoxDecoration(
                                      color: Soulm8Theme.successGreen,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: Colors.white, width: 1.8),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    companionName,
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: Soulm8Theme.inkPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    companionGender == 'male'
                                        ? 'Your Boyfriend • Online'
                                        : (companionGender == 'transgender'
                                            ? 'Your Soulmate • Online'
                                            : 'Your Girlfriend • Online'),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Soulm8Theme.inkSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    DynamicModeBadge(
                      mode: chatState.activeMode,
                      onTap: () => _showModeSelector(chatState.activeMode),
                    ),
                    const SizedBox(width: 6),
                    GlassIconButton(
                      icon: Icons.photo_library_outlined,
                      size: 36,
                      tooltip: 'Moments & Gallery',
                      onTap: () => context.push('/gallery'),
                    ),
                    const SizedBox(width: 6),
                    GlassIconButton(
                      icon: Icons.tune_rounded,
                      size: 36,
                      tooltip: 'Settings & Companion Style',
                      onTap: () => context.push('/settings'),
                    ),
                  ],
                ),
              ),

              // Compact Frosted Closeness Pulse Strip
              if (chatState.relationshipPulse != null)
                GestureDetector(
                  onTap: () => context.push('/memories'),
                  child: GlassContainer(
                    margin: const EdgeInsets.fromLTRB(14, 2, 14, 6),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    borderRadius: 16,
                    blurSigma: 14,
                    opacity: 0.80,
                    child: Row(
                      children: [
                        const Icon(Icons.favorite_rounded,
                            color: Soulm8Theme.primaryRose, size: 15),
                        const SizedBox(width: 8),
                        Text(
                          'Level ${chatState.relationshipPulse!['levelNumber'] ?? 1} · ${chatState.relationshipPulse!['levelTitle'] ?? 'Acquaintance'}',
                          style: const TextStyle(
                            color: Soulm8Theme.inkPrimary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: ((chatState
                                          .relationshipPulse!['closenessScore'] ??
                                      20) as num) /
                                  100.0,
                              backgroundColor: const Color(0xFFEBE4F3),
                              valueColor: const AlwaysStoppedAnimation(
                                  Soulm8Theme.primaryRose),
                              minHeight: 5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${chatState.relationshipPulse!['closenessScore'] ?? 20}%',
                          style: const TextStyle(
                            color: Soulm8Theme.primaryRose,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Quick Prompt Pills Row (like reference pill chips)
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  children: [
                    _actionChip(
                        '💋 Come closer',
                        () => _sendMessage(
                            'Come closer to me, baby... I want to feel your warm touch. ❤️')),
                    _actionChip(
                        '📸 Send photo',
                        () => _sendMessage(
                            'Can you send me a sweet photo of you right now? 🔥')),
                    _actionChip(
                        '🥺 Need a hug',
                        () => _sendMessage(
                            "I'm feeling lonely, come cuddle with me tightly... 🥰")),
                    _actionChip(
                        '❤️ Sweet whisper',
                        () => _sendMessage(
                            'Whisper something really sweet and romantic to me, baby. 💋')),
                    _actionChip(
                        '🎓 Train Style',
                        () => TrainingModal.show(context, companionName)),
                  ],
                ),
              ),
              const SizedBox(height: 6),

              // Chat Feed or Hero Orb Welcome State
              Expanded(
                child: chatState.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                            color: Soulm8Theme.primaryRose))
                    : chatState.messages.isEmpty && !chatState.isThinking
                        ? _buildWelcomeEmptyState(
                            companionName, companionAvatarUrl)
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            itemCount: chatState.messages.length +
                                (chatState.isThinking ? 1 : 0),
                            itemBuilder: (context, idx) {
                              if (idx == chatState.messages.length &&
                                  chatState.isThinking) {
                                return Align(
                                  alignment: Alignment.centerLeft,
                                  child: GlassContainer(
                                    margin: const EdgeInsets.symmetric(
                                        vertical: 8, horizontal: 4),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 12),
                                    borderRadius: 20,
                                    opacity: 0.90,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const IridescentGlassOrb(size: 20),
                                        const SizedBox(width: 10),
                                        Text(
                                          '$companionName is typing...',
                                          style: const TextStyle(
                                            color: Soulm8Theme.inkSecondary,
                                            fontSize: 13,
                                            fontStyle: FontStyle.italic,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              final msg = chatState.messages[idx];
                              final isUser =
                                  msg['isUser'] == true || msg['is_user'] == 1;
                              final content = msg['content'] ?? '';
                              final photoUrl =
                                  msg['photoUrl'] ?? msg['photo_url'];
                              final msgId = msg['id']?.toString() ?? '$idx';
                              final isLiked = _likedMessages.contains(msgId);
                              final timeText = _formatMsgTime(msg['createdAt']);

                              if (isUser) {
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Container(
                                        constraints: BoxConstraints(
                                          maxWidth: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.76,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16, vertical: 12),
                                        decoration: BoxDecoration(
                                          gradient:
                                              Soulm8Theme.sexyUserGradient,
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(22),
                                            topRight: Radius.circular(22),
                                            bottomLeft: Radius.circular(22),
                                            bottomRight: Radius.circular(6),
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Soulm8Theme.primaryRose
                                                  .withValues(alpha: 0.28),
                                              blurRadius: 14,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            if (photoUrl != null &&
                                                photoUrl
                                                    .toString()
                                                    .isNotEmpty) ...[
                                              GestureDetector(
                                                onTap: () =>
                                                    _openFullScreenImage(
                                                        context,
                                                        photoUrl.toString(),
                                                        'My Uploaded Photo',
                                                        'Me'),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                  child: CachedNetworkImage(
                                                    imageUrl:
                                                        photoUrl.toString(),
                                                    height: 200,
                                                    width: double.infinity,
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                            ],
                                            Text(
                                              content,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.w500,
                                                height: 1.4,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (timeText.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(right: 4),
                                          child: Text(
                                            timeText,
                                            style: const TextStyle(
                                              color: Soulm8Theme.inkSecondary,
                                              fontSize: 10.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              }

                              // Companion White Frosted Card Bubble (matches reference right chat screen)
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          top: 4, right: 8),
                                      child: ClipOval(
                                        child: CachedNetworkImage(
                                          imageUrl: companionAvatarUrl,
                                          width: 28,
                                          height: 28,
                                          fit: BoxFit.cover,
                                          errorWidget: (_, __, ___) =>
                                              const IridescentGlassOrb(
                                                  size: 28, animate: false),
                                        ),
                                      ),
                                    ),
                                    Flexible(
                                      child: Container(
                                        constraints: BoxConstraints(
                                          maxWidth: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.78,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (photoUrl != null &&
                                                photoUrl
                                                    .toString()
                                                    .isNotEmpty) ...[
                                              if (photoUrl
                                                  .toString()
                                                  .toLowerCase()
                                                  .endsWith('.mp4'))
                                                _buildVideoCard(
                                                    context,
                                                    photoUrl.toString(),
                                                    defaultAvatar)
                                              else
                                                _buildPhotoCard(
                                                  context,
                                                  photoUrl.toString(),
                                                  content.toString(),
                                                  companionName,
                                                ),
                                              const SizedBox(height: 6),
                                            ],
                                            if (msg['audioUrl'] != null &&
                                                msg['audioUrl']
                                                    .toString()
                                                    .isNotEmpty)
                                              GlassContainer(
                                                margin: const EdgeInsets.only(
                                                    bottom: 8),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 14,
                                                        vertical: 10),
                                                borderRadius: 16,
                                                opacity: 0.90,
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Container(
                                                      width: 34,
                                                      height: 34,
                                                      decoration:
                                                          const BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        gradient: Soulm8Theme
                                                            .roseGradient,
                                                      ),
                                                      child: const Icon(
                                                          Icons
                                                              .play_arrow_rounded,
                                                          color: Colors.white,
                                                          size: 20),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          'Voice Note • $companionName',
                                                          style:
                                                              const TextStyle(
                                                            color: Soulm8Theme
                                                                .inkPrimary,
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                        const Text(
                                                          'Neural Voice 🎙️',
                                                          style: TextStyle(
                                                            color: Soulm8Theme
                                                                .inkSecondary,
                                                            fontSize: 10.5,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            GestureDetector(
                                              onDoubleTap: () =>
                                                  _toggleMessageLike(msgId),
                                              child: GlassContainer(
                                                borderRadius: 20,
                                                blurSigma: 18,
                                                opacity: 0.90,
                                                borderColor: Colors.white,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 15,
                                                        vertical: 12),
                                                child: Text(
                                                  content,
                                                  style: const TextStyle(
                                                    color:
                                                        Soulm8Theme.inkPrimary,
                                                    fontSize: 14.5,
                                                    height: 1.45,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                if (timeText.isNotEmpty) ...[
                                                  Text(
                                                    timeText,
                                                    style: const TextStyle(
                                                      color: Soulm8Theme
                                                          .inkSecondary,
                                                      fontSize: 10.5,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                ],
                                                GestureDetector(
                                                  onTap: () =>
                                                      _toggleMessageLike(msgId),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        isLiked
                                                            ? Icons.favorite
                                                            : Icons
                                                                .favorite_border_rounded,
                                                        size: 14,
                                                        color: isLiked
                                                            ? Soulm8Theme
                                                                .primaryRose
                                                            : Soulm8Theme
                                                                .inkSecondary,
                                                      ),
                                                      if (isLiked) ...[
                                                        const SizedBox(
                                                            width: 4),
                                                        const Text(
                                                          'Loved',
                                                          style: TextStyle(
                                                            color: Soulm8Theme
                                                                .primaryRose,
                                                            fontSize: 10.5,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),

              // Signature Prism-Border Glass Composer Bar (matches bottom of center/right reference screens!)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
                child: PrismGlassCard(
                  borderRadius: 24,
                  padding: const EdgeInsets.fromLTRB(14, 8, 12, 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: _textController,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                        style: const TextStyle(
                          color: Soulm8Theme.inkPrimary,
                          fontSize: 14.5,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Message $companionName...',
                          hintStyle: const TextStyle(
                            color: Soulm8Theme.inkSecondary,
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => _showPhotoSendModal(companionName),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3EFF8),
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Soulm8Theme.hairlineBorder),
                              ),
                              child: const Icon(Icons.attach_file_rounded,
                                  color: Soulm8Theme.inkPrimary, size: 17),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _triggerLoveReaction,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFDF0F8),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Soulm8Theme.primaryRose
                                      .withValues(alpha: 0.25),
                                ),
                              ),
                              child: const Icon(Icons.favorite_rounded,
                                  color: Soulm8Theme.primaryRose, size: 17),
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () =>
                                TrainingModal.show(context, companionName),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3EFF8),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: Soulm8Theme.hairlineBorder),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.auto_awesome_rounded,
                                      color: Soulm8Theme.inkPrimary, size: 14),
                                  SizedBox(width: 5),
                                  Text(
                                    'Train',
                                    style: TextStyle(
                                      color: Soulm8Theme.inkPrimary,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _sendMessage,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 9),
                              decoration: BoxDecoration(
                                gradient: Soulm8Theme.roseGradient,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Soulm8Theme.primaryRose
                                        .withValues(alpha: 0.30),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.send_rounded,
                                      color: Colors.white, size: 15),
                                  SizedBox(width: 6),
                                  Text(
                                    'Send',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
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

  Widget _buildVideoCard(
      BuildContext context, String videoUrl, String fallbackImg) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            title: const Row(
              children: [
                Icon(Icons.videocam_rounded, color: Soulm8Theme.primaryRose),
                SizedBox(width: 8),
                Text('Dance Video 💃',
                    style: TextStyle(
                        color: Soulm8Theme.inkPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.bold)),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CachedNetworkImage(
                    imageUrl: fallbackImg,
                    height: 170,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  videoUrl,
                  style: const TextStyle(
                      color: Soulm8Theme.inkSecondary, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close',
                    style: TextStyle(color: Soulm8Theme.primaryRose)),
              ),
            ],
          ),
        );
      },
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white,
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Soulm8Theme.primaryRose.withValues(alpha: 0.14),
              blurRadius: 12,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(19),
              child: CachedNetworkImage(
                imageUrl: fallbackImg,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: Soulm8Theme.roseGradient,
              ),
              child: const Icon(Icons.play_arrow_rounded,
                  color: Colors.white, size: 32),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoCard(BuildContext context, String url, String caption,
      String companionName) {
    return GestureDetector(
      onTap: () => _openFullScreenImage(context, url, caption, companionName),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white, width: 1.8),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF9368B7).withValues(alpha: 0.14),
              blurRadius: 14,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(19),
          child: Stack(
            children: [
              CachedNetworkImage(
                imageUrl: url,
                height: 240,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  height: 240,
                  color: Soulm8Theme.cardSurfaceLight,
                  child: const Center(
                    child: CircularProgressIndicator(
                        color: Soulm8Theme.primaryRose),
                  ),
                ),
                errorWidget: (_, __, ___) => Container(
                  height: 240,
                  color: Soulm8Theme.cardSurfaceLight,
                  child: const Center(
                    child: Icon(Icons.broken_image_rounded,
                        color: Soulm8Theme.inkSecondary, size: 36),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: GlassPill(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.zoom_in_rounded,
                          color: Soulm8Theme.primaryRose, size: 15),
                      SizedBox(width: 4),
                      Text(
                        'Full View',
                        style: TextStyle(
                            color: Soulm8Theme.inkPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700),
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

  Widget _buildWelcomeEmptyState(String companionName, String avatarUrl) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ShaderMask(
              shaderCallback: (bounds) =>
                  Soulm8Theme.roseGradient.createShader(bounds),
              child: Text(
                'Heartfelt Conversations\nwith $companionName',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Stack(
              alignment: Alignment.center,
              children: [
                const IridescentGlassOrb(size: 122, showReflection: true),
                Positioned(
                  top: 6,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Soulm8Theme.primaryRose.withValues(alpha: 0.25),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: avatarUrl,
                        width: 32,
                        height: 32,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Text(
              'Share your day, flirt playfully, or open your heart — your companion remembers what matters.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Soulm8Theme.inkSecondary,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                _emptyStatePrompt('💬 "Hey, how was your day?"',
                    () => _sendMessage('Hey, how was your day? 🥰')),
                _emptyStatePrompt(
                    '📸 "Send me a sweet selfie"',
                    () => _sendMessage(
                        'Can you send me a sweet photo, baby? 🔥')),
                _emptyStatePrompt(
                    '🥺 "Need a warm hug tonight"',
                    () => _sendMessage(
                        "I'm feeling lonely tonight, hug me tightly... ❤️")),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyStatePrompt(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        borderRadius: 18,
        opacity: 0.88,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        child: Text(
          label,
          style: const TextStyle(
            color: Soulm8Theme.inkPrimary,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _actionChip(String text, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: GestureDetector(
        onTap: onTap,
        child: GlassPill(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Center(
            child: Text(
              text,
              style: const TextStyle(
                color: Soulm8Theme.inkPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openFullScreenImage(BuildContext context, String imageUrl,
      String caption, [String companionName = 'Mira']) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.90),
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 0.7,
                  maxScale: 5.0,
                  clipBehavior: Clip.none,
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    placeholder: (_, __) => const Center(
                      child: CircularProgressIndicator(
                          color: Soulm8Theme.primaryRose),
                    ),
                    errorWidget: (_, __, ___) => const Center(
                      child: Icon(Icons.broken_image_rounded,
                          color: Colors.white54, size: 50),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(dialogContext).padding.top + 16,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GlassPill(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      child: Text(
                        '$companionName • Photo',
                        style: const TextStyle(
                          color: Soulm8Theme.inkPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    GlassIconButton(
                      icon: Icons.close_rounded,
                      onTap: () => Navigator.of(dialogContext).pop(),
                    ),
                  ],
                ),
              ),
              if (caption.isNotEmpty)
                Positioned(
                  bottom: MediaQuery.of(dialogContext).padding.bottom + 24,
                  left: 20,
                  right: 20,
                  child: GlassContainer(
                    borderRadius: 18,
                    opacity: 0.92,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 14),
                    child: Text(
                      caption,
                      style: const TextStyle(
                        color: Soulm8Theme.inkPrimary,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
