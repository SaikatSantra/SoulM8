import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../app/theme.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/socket_client.dart';
import '../../../core/widgets/dynamic_mode_badge.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../../core/widgets/soul_button.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../friends/presentation/friends_controller.dart';
import '../../ai_companion/presentation/companion_settings_dialog.dart';
import '../../ai_companion/presentation/touch_and_play_dialog.dart';
import 'edit_profile_dialog.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _searchController = TextEditingController();
  bool _filterOnlyStartedChats = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(authControllerProvider).isAuthenticated) {
        ref.read(friendsControllerProvider.notifier).loadFriends();
        _setupRealtimeNotifications();
      }
    });
  }

  void _setupRealtimeNotifications() {
    SocketClient.addConnectListener((socket) {
      socket.off('friend:added');
      socket.on('friend:added', (data) {
        if (!mounted) return;
        final msg = data?['message'] ?? 'Someone connected with you on Soulm8!';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Soulm8Theme.primaryRose,
            content: Row(
              children: [
                const Icon(Icons.person_add, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(msg,
                        style: const TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),
            duration: const Duration(seconds: 4),
          ),
        );
        ref.read(friendsControllerProvider.notifier).loadFriends();
      });

      socket.off('notification:new_message');
      socket.on('notification:new_message', (data) {
        if (!mounted) return;
        final senderName = data?['senderName'] ?? 'Friend';
        final content = data?['content'] ?? '';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Soulm8Theme.inkPrimary,
            content: Row(
              children: [
                const Icon(Icons.chat_bubble_outline,
                    color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '💬 $senderName: $content',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            duration: const Duration(seconds: 4),
          ),
        );
        ref.read(friendsControllerProvider.notifier).loadFriends();
      });
    });
  }

  void _openEditProfile() {
    final user = ref.read(authControllerProvider).user;
    showDialog(
      context: context,
      builder: (_) => EditProfileDialog(currentUser: user),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openChatWithUser(Map<String, dynamic> userMap) async {
    _searchController.clear();
    ref.read(friendsControllerProvider.notifier).search('');
    await context.push('/chat/${userMap['id']}', extra: userMap);
    ref.read(friendsControllerProvider.notifier).loadFriends();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final friendsState = ref.watch(friendsControllerProvider);
    final user = authState.user;

    final companion = user?['companion'];
    final companionName = companion?['name'] ?? 'Mira';
    final companionAge = companion?['age'] ?? 23;
    final rawGender = (companion?['gender'] ?? 'female').toString().toLowerCase();
    final companionGenderLabel = rawGender == 'male'
        ? 'Male'
        : (rawGender == 'transgender' ? 'Trans' : 'Female');
    final companionMode = companion?['currentMode'] ?? 'ROMANTIC';
    final rawCompanionAvatar = companion?['avatarUrl']?.toString() ?? '';
    final companionAvatarUrl = rawCompanionAvatar.startsWith('http://localhost:5000')
        ? '${ApiConstants.socketUrl}${rawCompanionAvatar.substring('http://localhost:5000'.length)}'
        : (rawCompanionAvatar.startsWith('/')
            ? '${ApiConstants.socketUrl}$rawCompanionAvatar'
            : rawCompanionAvatar);

    final allFriends = friendsState.friends;
    final activeChats = allFriends
        .where((f) => f['hasStartedChat'] == true || f['lastMessage'] != null)
        .toList();
    final displayedFriends = _filterOnlyStartedChats ? activeChats : allFriends;

    return Scaffold(
      backgroundColor: Soulm8Theme.canvasLight,
      body: AmbientGlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Clean Frosted Top Navigation (matches reference layout)
              FrostedTopBar(
                leading: GlassIconButton(
                  icon: Icons.settings_outlined,
                  tooltip: 'Settings & Preferences',
                  onTap: () => context.push('/settings'),
                ),
                center: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IridescentGlassOrb(size: 28, animate: false),
                    SizedBox(width: 8),
                    Text(
                      'Soulm8',
                      style: TextStyle(
                        color: Soulm8Theme.inkPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
                actions: [
                  GlassIconButton(
                    icon: Icons.psychology_outlined,
                    iconColor: Soulm8Theme.primaryRose,
                    tooltip: 'AI Memories & Diary',
                    onTap: () => context.push('/memories'),
                  ),
                ],
              ),

              Expanded(
                child: RefreshIndicator(
                  color: Soulm8Theme.primaryRose,
                  onRefresh: () async {
                    await ref
                        .read(friendsControllerProvider.notifier)
                        .loadFriends();
                    await ref
                        .read(authControllerProvider.notifier)
                        .checkInitialAuth();
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18.0, vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // User Profile Header Card
                        GlassContainer(
                          borderRadius: 24,
                          blurSigma: 20,
                          opacity: 0.84,
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: _openEditProfile,
                                child: Stack(
                                  alignment: Alignment.bottomRight,
                                  children: [
                                    CircleAvatar(
                                      radius: 30,
                                      backgroundColor: Soulm8Theme.primaryRose
                                          .withValues(alpha: 0.14),
                                      backgroundImage:
                                          user?['avatarUrl'] != null
                                              ? NetworkImage(user!['avatarUrl'])
                                              : null,
                                      child: user?['avatarUrl'] == null
                                          ? const Icon(Icons.person_rounded,
                                              color: Soulm8Theme.primaryRose,
                                              size: 30)
                                          : null,
                                    ),
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Soulm8Theme.primaryRose,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: Colors.white, width: 1.5),
                                      ),
                                      child: const Icon(Icons.edit_rounded,
                                          color: Colors.white, size: 11),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user?['displayName'] ?? 'Soul Traveler',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: Soulm8Theme.inkPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      user?['email'] ??
                                          user?['phoneNumber'] ??
                                          '',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: Soulm8Theme.inkSecondary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      user?['bio'] ??
                                          'Finding peace, warmth, and connection.',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Soulm8Theme.primaryRose,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              GlassIconButton(
                                icon: Icons.tune_rounded,
                                size: 36,
                                tooltip: 'Edit Profile & Photo',
                                onTap: _openEditProfile,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Featured AI Companion Prism Card
                        PrismGlassCard(
                          borderRadius: 26,
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  if (companionAvatarUrl.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: Soulm8Theme.roseGradient,
                                      ),
                                      child: CircleAvatar(
                                        radius: 21,
                                        backgroundColor: Colors.white,
                                        backgroundImage:
                                            CachedNetworkImageProvider(
                                          companionAvatarUrl,
                                        ),
                                      ),
                                    )
                                  else
                                    const IridescentGlassOrb(size: 46),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'AI Companion • $companionName',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 16.5,
                                            fontWeight: FontWeight.w800,
                                            color: Soulm8Theme.inkPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Age $companionAge • $companionGenderLabel',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Soulm8Theme.inkSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  DynamicModeBadge(mode: companionMode),
                                ],
                              ),
                              const SizedBox(height: 16),
                              SoulButton(
                                text: 'Chat with $companionName',
                                icon: Icons.chat_bubble_rounded,
                                onPressed: () => context.push('/ai-chat'),
                              ),
                              const SizedBox(height: 10),
                              SoulButton(
                                text: 'Play with me',
                                icon: Icons.touch_app_rounded,
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFEC4899),
                                    Color(0xFF8B5CF6),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                onPressed: () => TouchAndPlayDialog.show(
                                  context,
                                  initialGender:
                                      (companion?['gender'] ?? 'female')
                                          .toString(),
                                  companionName: companionName,
                                ),
                              ),
                              const SizedBox(height: 10),
                              SoulButton(
                                text: 'Customize Partner (Image, Name, Age, Gender)',
                                icon: Icons.tune_rounded,
                                isGlassySecondary: true,
                                onPressed: () => CompanionSettingsDialog.show(
                                  context,
                                  initialProfile: companion,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Friend Search Bar (matches Inbox Search bar in reference)
                        const Text(
                          'Inbox & Friends',
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: Soulm8Theme.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        GlassContainer(
                          borderRadius: 18,
                          blurSigma: 14,
                          opacity: 0.86,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF9368B7)
                                  .withValues(alpha: 0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ],
                          child: TextField(
                            controller: _searchController,
                            onChanged: (val) {
                              ref
                                  .read(friendsControllerProvider.notifier)
                                  .search(val);
                            },
                            style: const TextStyle(
                                color: Soulm8Theme.inkPrimary, fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Search friends by mobile or email...',
                              hintStyle: const TextStyle(
                                  color: Soulm8Theme.inkSecondary,
                                  fontSize: 13.5),
                              prefixIcon: const Icon(Icons.search_rounded,
                                  color: Soulm8Theme.inkSecondary, size: 21),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear_rounded,
                                          color: Soulm8Theme.inkSecondary,
                                          size: 18),
                                      onPressed: () {
                                        _searchController.clear();
                                        ref
                                            .read(friendsControllerProvider
                                                .notifier)
                                            .search('');
                                      },
                                    )
                                  : null,
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                            ),
                          ),
                        ),

                        // Search Results Card
                        if (friendsState.searchResults.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          GlassContainer(
                            borderRadius: 20,
                            opacity: 0.88,
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Search Results',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Soulm8Theme.primaryRose,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: friendsState.searchResults.length,
                                  separatorBuilder: (_, __) => const Divider(
                                      color: Soulm8Theme.hairlineBorder),
                                  itemBuilder: (context, idx) {
                                    final item =
                                        friendsState.searchResults[idx];
                                    return ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: CircleAvatar(
                                        backgroundColor: Soulm8Theme
                                            .primaryRose
                                            .withValues(alpha: 0.12),
                                        backgroundImage: item['avatarUrl'] !=
                                                null
                                            ? NetworkImage(item['avatarUrl'])
                                            : null,
                                        child: item['avatarUrl'] == null
                                            ? const Icon(Icons.person_rounded,
                                                color: Soulm8Theme.primaryRose)
                                            : null,
                                      ),
                                      title: Text(
                                        item['displayName'] ?? '',
                                        style: const TextStyle(
                                            color: Soulm8Theme.inkPrimary,
                                            fontWeight: FontWeight.w700),
                                      ),
                                      subtitle: Text(
                                        item['phoneNumber'] ??
                                            item['email'] ??
                                            '',
                                        style: const TextStyle(
                                            color: Soulm8Theme.inkSecondary,
                                            fontSize: 12),
                                      ),
                                      trailing: GestureDetector(
                                        onTap: () async {
                                          await ref
                                              .read(friendsControllerProvider
                                                  .notifier)
                                              .addFriend(item['id']);
                                          _openChatWithUser(item);
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 14, vertical: 8),
                                          decoration: BoxDecoration(
                                            gradient: Soulm8Theme.roseGradient,
                                            borderRadius:
                                                BorderRadius.circular(18),
                                          ),
                                          child: const Text(
                                            'Start Chat',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),

                        // Recent Conversations Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                _filterOnlyStartedChats
                                    ? 'Recent Conversations'
                                    : 'All Friends & Chats',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  color: Soulm8Theme.inkPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _filterOnlyStartedChats =
                                      !_filterOnlyStartedChats;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _filterOnlyStartedChats
                                      ? Soulm8Theme.inkPrimary
                                      : Colors.white.withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: _filterOnlyStartedChats
                                        ? Soulm8Theme.inkPrimary
                                        : Soulm8Theme.hairlineBorder,
                                  ),
                                ),
                                child: Text(
                                  _filterOnlyStartedChats
                                      ? 'Active (${activeChats.length})'
                                      : 'All (${allFriends.length})',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: _filterOnlyStartedChats
                                        ? Colors.white
                                        : Soulm8Theme.inkPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        if (friendsState.isLoading) ...[
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24.0),
                              child: CircularProgressIndicator(
                                  color: Soulm8Theme.primaryRose),
                            ),
                          ),
                        ] else if (displayedFriends.isEmpty) ...[
                          GlassContainer(
                            borderRadius: 22,
                            opacity: 0.82,
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Icon(Icons.chat_bubble_outline_rounded,
                                    size: 42,
                                    color: Soulm8Theme.primaryRose
                                        .withValues(alpha: 0.55)),
                                const SizedBox(height: 10),
                                Text(
                                  _filterOnlyStartedChats
                                      ? 'No active chats yet'
                                      : 'No friends yet',
                                  style: const TextStyle(
                                      color: Soulm8Theme.inkPrimary,
                                      fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _filterOnlyStartedChats
                                      ? 'Search for a contact above and send a message to start a chat!'
                                      : 'Search above using a mobile number or email to add friends.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Soulm8Theme.inkSecondary,
                                      fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: displayedFriends.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = displayedFriends[index];
                              final friend = item['friend'];
                              final lastMsg = item['lastMessage'];
                              final unreadCount = item['unreadCount'] ?? 0;
                              final hasStartedChat =
                                  item['hasStartedChat'] == true ||
                                      lastMsg != null;

                              String timeString = '';
                              if (lastMsg != null &&
                                  lastMsg['createdAt'] != null) {
                                final dt =
                                    DateTime.tryParse(lastMsg['createdAt']);
                                if (dt != null) {
                                  timeString =
                                      DateFormat('hh:mm a').format(dt.toLocal());
                                }
                              }

                              return GlassContainer(
                                borderRadius: 20,
                                blurSigma: 14,
                                opacity: 0.86,
                                borderColor: unreadCount > 0
                                    ? Soulm8Theme.primaryRose
                                        .withValues(alpha: 0.45)
                                    : Colors.white,
                                child: ListTile(
                                  onTap: () => _openChatWithUser(friend),
                                  leading: CircleAvatar(
                                    radius: 23,
                                    backgroundColor: Soulm8Theme.primaryRose
                                        .withValues(alpha: 0.14),
                                    backgroundImage: friend['avatarUrl'] != null
                                        ? NetworkImage(friend['avatarUrl'])
                                        : null,
                                    child: friend['avatarUrl'] == null
                                        ? const Icon(Icons.person_rounded,
                                            color: Soulm8Theme.primaryRose)
                                        : null,
                                  ),
                                  title: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          friend['displayName'] ?? 'Friend',
                                          style: const TextStyle(
                                            color: Soulm8Theme.inkPrimary,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (timeString.isNotEmpty)
                                        Text(
                                          timeString,
                                          style: const TextStyle(
                                            color: Soulm8Theme.inkSecondary,
                                            fontSize: 11,
                                          ),
                                        ),
                                    ],
                                  ),
                                  subtitle: Row(
                                    children: [
                                      if (lastMsg != null &&
                                          lastMsg['isSender'] == true) ...[
                                        Icon(
                                          lastMsg['status'] == 'READ'
                                              ? Icons.done_all_rounded
                                              : Icons.check_rounded,
                                          size: 14,
                                          color: lastMsg['status'] == 'READ'
                                              ? Soulm8Theme.primaryRose
                                              : Soulm8Theme.inkSecondary,
                                        ),
                                        const SizedBox(width: 4),
                                      ],
                                      Expanded(
                                        child: Text(
                                          lastMsg != null
                                              ? lastMsg['content']
                                              : (hasStartedChat
                                                  ? 'Chat started'
                                                  : 'Tap to start 1-on-1 chat...'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: unreadCount > 0
                                                ? Soulm8Theme.inkPrimary
                                                : Soulm8Theme.inkSecondary,
                                            fontSize: 13,
                                            fontWeight: unreadCount > 0
                                                ? FontWeight.w700
                                                : FontWeight.normal,
                                            fontStyle: lastMsg == null
                                                ? FontStyle.italic
                                                : FontStyle.normal,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing: unreadCount > 0
                                      ? Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            gradient: Soulm8Theme.roseGradient,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            '$unreadCount',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        )
                                      : const Icon(
                                          Icons.chat_bubble_outline_rounded,
                                          color: Soulm8Theme.inkSecondary,
                                          size: 18,
                                        ),
                                ),
                              );
                            },
                          ),
                        ],
                        const SizedBox(height: 36),
                      ],
                    ),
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
