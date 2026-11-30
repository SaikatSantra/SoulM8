import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../../core/widgets/soul_button.dart';
import '../../../core/widgets/soul_text_field.dart';
import 'human_chat_controller.dart';

class HumanChatScreen extends ConsumerStatefulWidget {
  final String friendId;
  final Map<String, dynamic>? friendData;

  const HumanChatScreen({
    super.key,
    required this.friendId,
    this.friendData,
  });

  @override
  ConsumerState<HumanChatScreen> createState() => _HumanChatScreenState();
}

class _HumanChatScreenState extends ConsumerState<HumanChatScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    final text = _textController.text;
    if (text.trim().isEmpty) return;

    ref
        .read(humanChatControllerProvider(widget.friendId).notifier)
        .sendMessage(text);
    _textController.clear();
    _scrollToBottom();
  }

  void _sendImageMessage(String imageUrl, [String? caption]) {
    final text =
        caption?.trim().isNotEmpty == true ? caption!.trim() : '📷 Photo';
    ref
        .read(humanChatControllerProvider(widget.friendId).notifier)
        .sendMessage(text, mediaUrl: imageUrl);
    _scrollToBottom();
  }

  void _showImagePickerModal() {
    final photoPresets = [
      {
        'name': 'Chai ☕',
        'url':
            'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=600&q=80'
      },
      {
        'name': 'Sunset 🌅',
        'url':
            'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=600&q=80'
      },
      {
        'name': 'Roses 🌹',
        'url':
            'https://images.unsplash.com/photo-1490750967868-88aa4486c946?auto=format&fit=crop&w=600&q=80'
      },
      {
        'name': 'Cute Pet 🐱',
        'url':
            'https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?auto=format&fit=crop&w=600&q=80'
      },
      {
        'name': 'Rain 🌧️',
        'url':
            'https://images.unsplash.com/photo-1515694346937-94d85e41e6f0?auto=format&fit=crop&w=600&q=80'
      },
      {
        'name': 'Cozy Read 📖',
        'url':
            'https://images.unsplash.com/photo-1512820790803-83ca734da794?auto=format&fit=crop&w=600&q=80'
      },
    ];

    final urlController = TextEditingController();
    final captionController = TextEditingController();
    String selectedUrl = photoPresets[0]['url']!;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return GlassContainer(
            borderRadius: 28,
            opacity: 0.94,
            borderColor: Colors.white,
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Send a Photo',
                        style: TextStyle(
                            color: Soulm8Theme.inkPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w800),
                      ),
                      GlassIconButton(
                        icon: Icons.close_rounded,
                        size: 34,
                        onTap: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: CachedNetworkImage(
                        imageUrl: urlController.text.trim().isNotEmpty
                            ? urlController.text.trim()
                            : selectedUrl,
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                          height: 150,
                          color: Soulm8Theme.cardSurfaceLight,
                          child: const Center(
                              child: Icon(Icons.broken_image_rounded,
                                  color: Soulm8Theme.inkSecondary)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text('Quick Cozy Presets:',
                      style: TextStyle(
                          color: Soulm8Theme.primaryRose,
                          fontSize: 13,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: photoPresets.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final p = photoPresets[i];
                        final isSel = selectedUrl == p['url'];
                        return ChoiceChip(
                          label: Text(p['name']!),
                          selected: isSel,
                          selectedColor: Soulm8Theme.primaryRose,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                              color: isSel
                                  ? Colors.white
                                  : Soulm8Theme.inkPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12),
                          onSelected: (_) {
                            setModalState(() {
                              selectedUrl = p['url']!;
                              urlController.clear();
                            });
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  SoulTextField(
                    controller: urlController,
                    hintText: 'Or paste image URL...',
                    onChanged: (_) => setModalState(() {}),
                  ),
                  const SizedBox(height: 10),
                  SoulTextField(
                    controller: captionController,
                    hintText: 'Add a warm caption...',
                  ),
                  const SizedBox(height: 16),
                  SoulButton(
                    text: 'Send Photo',
                    icon: Icons.send_rounded,
                    onPressed: () {
                      final targetUrl = urlController.text.trim().isNotEmpty
                          ? urlController.text.trim()
                          : selectedUrl;
                      Navigator.pop(ctx);
                      _sendImageMessage(
                          targetUrl, captionController.text.trim());
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ChatState>(humanChatControllerProvider(widget.friendId),
        (prev, next) {
      if (prev?.messages.length != next.messages.length) {
        _scrollToBottom();
      }
    });

    final chatState = ref.watch(humanChatControllerProvider(widget.friendId));
    final friendName = widget.friendData?['displayName'] ?? 'Friend';
    final avatarUrl = widget.friendData?['avatarUrl'];

    return Scaffold(
      backgroundColor: Soulm8Theme.canvasLight,
      body: AmbientGlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Clean Frosted Header Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                child: Row(
                  children: [
                    GlassIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      size: 38,
                      onTap: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/profile');
                        }
                      },
                    ),
                    const SizedBox(width: 12),
                    CircleAvatar(
                      radius: 19,
                      backgroundColor:
                          Soulm8Theme.primaryRose.withValues(alpha: 0.14),
                      backgroundImage:
                          avatarUrl != null ? NetworkImage(avatarUrl) : null,
                      child: avatarUrl == null
                          ? const Icon(Icons.person_rounded,
                              color: Soulm8Theme.primaryRose, size: 20)
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            friendName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Soulm8Theme.inkPrimary,
                            ),
                          ),
                          Text(
                            chatState.isFriendTyping
                                ? 'typing...'
                                : 'Private direct chat',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: chatState.isFriendTyping
                                  ? Soulm8Theme.primaryRose
                                  : Soulm8Theme.inkSecondary,
                              fontStyle: chatState.isFriendTyping
                                  ? FontStyle.italic
                                  : FontStyle.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Messages Feed
              Expanded(
                child: chatState.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                            color: Soulm8Theme.primaryRose))
                    : chatState.messages.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: GlassContainer(
                                borderRadius: 24,
                                opacity: 0.84,
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const IridescentGlassOrb(size: 64),
                                    const SizedBox(height: 14),
                                    Text(
                                      'Say hello to $friendName!',
                                      style: const TextStyle(
                                          color: Soulm8Theme.inkPrimary,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Start your private, judgment-free conversation.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          color: Soulm8Theme.inkSecondary,
                                          fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            itemCount: chatState.messages.length,
                            itemBuilder: (context, idx) {
                              final msg = chatState.messages[idx];
                              final isMe = msg['isMe'] == true;
                              final content = msg['content'] ?? '';
                              final createdAt = msg['createdAt'] != null
                                  ? DateTime.tryParse(msg['createdAt'])
                                  : null;
                              final timeStr = createdAt != null
                                  ? DateFormat('hh:mm a')
                                      .format(createdAt.toLocal())
                                  : '';

                              return Align(
                                alignment: isMe
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 5),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 15, vertical: 11),
                                  constraints: BoxConstraints(
                                    maxWidth:
                                        MediaQuery.of(context).size.width *
                                            0.76,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: isMe
                                        ? Soulm8Theme.sexyUserGradient
                                        : null,
                                    color: isMe
                                        ? null
                                        : Colors.white.withValues(alpha: 0.90),
                                    borderRadius: BorderRadius.only(
                                      topLeft: const Radius.circular(20),
                                      topRight: const Radius.circular(20),
                                      bottomLeft: Radius.circular(isMe ? 20 : 6),
                                      bottomRight:
                                          Radius.circular(isMe ? 6 : 20),
                                    ),
                                    border: isMe
                                        ? null
                                        : Border.all(
                                            color: Colors.white, width: 1.2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: (isMe
                                                ? Soulm8Theme.primaryRose
                                                : const Color(0xFF9368B7))
                                            .withValues(alpha: 0.14),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: isMe
                                        ? CrossAxisAlignment.end
                                        : CrossAxisAlignment.start,
                                    children: [
                                      if (msg['mediaUrl'] != null &&
                                          msg['mediaUrl']
                                              .toString()
                                              .isNotEmpty) ...[
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          child: CachedNetworkImage(
                                            imageUrl:
                                                msg['mediaUrl'].toString(),
                                            height: 180,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            placeholder: (_, __) => Container(
                                              height: 180,
                                              color:
                                                  Soulm8Theme.cardSurfaceLight,
                                              child: const Center(
                                                child:
                                                    CircularProgressIndicator(
                                                        color: Soulm8Theme
                                                            .primaryRose,
                                                        strokeWidth: 2),
                                              ),
                                            ),
                                            errorWidget: (_, __, ___) =>
                                                const Icon(Icons.broken_image,
                                                    color: Soulm8Theme
                                                        .inkSecondary),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                      ],
                                      if (content.isNotEmpty &&
                                          content != '📷 Photo') ...[
                                        Text(
                                          content,
                                          style: TextStyle(
                                            color: isMe
                                                ? Colors.white
                                                : Soulm8Theme.inkPrimary,
                                            fontSize: 14.5,
                                            height: 1.4,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                      ],
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            timeStr,
                                            style: TextStyle(
                                              color: isMe
                                                  ? Colors.white70
                                                  : Soulm8Theme.inkSecondary,
                                              fontSize: 10,
                                            ),
                                          ),
                                          if (isMe) ...[
                                            const SizedBox(width: 4),
                                            Icon(
                                              msg['status'] == 'READ'
                                                  ? Icons.done_all_rounded
                                                  : Icons.check_rounded,
                                              size: 13,
                                              color: Colors.white,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),

              // Bottom Prism Composer Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
                child: PrismGlassCard(
                  borderRadius: 24,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Send Photo',
                        icon: const Icon(Icons.photo_camera_outlined,
                            color: Soulm8Theme.inkPrimary),
                        onPressed: _showImagePickerModal,
                      ),
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          onSubmitted: (_) => _sendMessage(),
                          style: const TextStyle(
                              color: Soulm8Theme.inkPrimary, fontSize: 14.5),
                          decoration: const InputDecoration(
                            hintText: 'Type a message...',
                            hintStyle: TextStyle(
                                color: Soulm8Theme.inkSecondary, fontSize: 14),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: _sendMessage,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: Soulm8Theme.roseGradient,
                          ),
                          child: const Icon(Icons.send_rounded,
                              color: Colors.white, size: 18),
                        ),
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
}
