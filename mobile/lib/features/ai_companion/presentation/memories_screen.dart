import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../../core/widgets/soul_button.dart';
import '../../../core/widgets/soul_text_field.dart';
import 'ai_chat_controller.dart';

class MemoriesScreen extends ConsumerStatefulWidget {
  const MemoriesScreen({super.key});

  @override
  ConsumerState<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends ConsumerState<MemoriesScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _pulse;
  List<Map<String, dynamic>> _facts = [];
  String _selectedCategory = 'ALL';

  final List<String> _categoryTabs = [
    'ALL',
    'PREFERENCE',
    'BIOGRAPHICAL',
    'RELATIONSHIP',
    'EMOTIONAL_TRIGGER',
  ];

  @override
  void initState() {
    super.initState();
    _fetchMemories();
  }

  Future<void> _fetchMemories() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(aiCompanionRepositoryProvider);
      final data = await repo.getMemories();
      setState(() {
        _pulse = data['pulse'];
        _facts = List<Map<String, dynamic>>.from(data['facts'] ?? []);
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredFacts {
    if (_selectedCategory == 'ALL') return _facts;
    return _facts
        .where((f) =>
            (f['category']?.toString().toUpperCase() ?? '') ==
            _selectedCategory)
        .toList();
  }

  Future<void> _deleteSingleFact(String id) async {
    try {
      final repo = ref.read(aiCompanionRepositoryProvider);
      await repo.deleteMemory(id);
      setState(() {
        _facts.removeWhere((f) => f['id'] == id);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Memory permanently erased.')),
        );
      }
    } catch (_) {}
  }

  void _showAddMemoryDialog() {
    final keyController = TextEditingController();
    final valueController = TextEditingController();
    String selectedCat = 'PREFERENCE';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Dialog(
          backgroundColor: Colors.transparent,
          child: GlassContainer(
            borderRadius: 26,
            opacity: 0.94,
            borderColor: Colors.white,
            padding: const EdgeInsets.all(22),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.bookmark_add_rounded,
                          color: Soulm8Theme.primaryRose),
                      SizedBox(width: 8),
                      Text(
                        'Teach Companion a Fact',
                        style: TextStyle(
                            color: Soulm8Theme.inkPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Category',
                      style: TextStyle(
                          color: Soulm8Theme.inkPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCat,
                    dropdownColor: Colors.white,
                    style: const TextStyle(
                        color: Soulm8Theme.inkPrimary, fontSize: 13.5),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: Soulm8Theme.hairlineBorder),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: 'PREFERENCE',
                          child: Text('Preference (Food, Music, Style)')),
                      DropdownMenuItem(
                          value: 'BIOGRAPHICAL',
                          child: Text('Biographical (Name, Work, City)')),
                      DropdownMenuItem(
                          value: 'RELATIONSHIP',
                          child: Text('Relationship (Nicknames, Bond)')),
                      DropdownMenuItem(
                          value: 'EMOTIONAL_TRIGGER',
                          child: Text('Emotional (Comforts, Feelings)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedCat = val);
                    },
                  ),
                  const SizedBox(height: 14),
                  SoulTextField(
                    controller: keyController,
                    labelText: 'Fact Topic (Key)',
                    hintText: 'e.g. favorite_coffee, favorite_song',
                  ),
                  const SizedBox(height: 14),
                  SoulTextField(
                    controller: valueController,
                    labelText: 'Detail to Remember',
                    hintText: 'e.g. Loves warm black coffee',
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: SoulButton(
                          text: 'Cancel',
                          isGlassySecondary: true,
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SoulButton(
                          text: 'Save Fact',
                          onPressed: () async {
                            final k = keyController.text.trim();
                            final v = valueController.text.trim();
                            if (k.isEmpty || v.isEmpty) return;

                            Navigator.pop(ctx);
                            setState(() => _isLoading = true);
                            try {
                              final repo =
                                  ref.read(aiCompanionRepositoryProvider);
                              await repo.addMemory(selectedCat, k, v);
                              await _fetchMemories();
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Memory saved! Companion remembers this.')),
                                );
                              }
                            } catch (_) {
                              setState(() => _isLoading = false);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleCompletePurge() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Purge All Memory & Chats?',
          style: TextStyle(
              color: Soulm8Theme.inkPrimary, fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'This will permanently wipe all facts Soulm8 has learned about you, reset your emotional closeness score, and delete your AI chat history. This action cannot be undone.',
          style: TextStyle(color: Soulm8Theme.inkSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: Soulm8Theme.inkSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('1-Click Purge All',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);
      try {
        final repo = ref.read(aiCompanionRepositoryProvider);
        await repo.purgeAllMemories();
        ref.read(aiChatControllerProvider.notifier).loadHistory();
        await _fetchMemories();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('All personal memories purged. Fresh slate.')),
          );
        }
      } catch (e) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final score = ((_pulse?['closenessScore'] ?? 15) as num).toInt();
    final mood = (_pulse?['currentMood'] ?? 'Warm & curious').toString();

    int levelNum = 1;
    String levelName = 'Acquaintance';
    String milestoneDesc = 'Next: Close Friend (Level 2 at 30%)';

    if (score >= 80) {
      levelNum = 4;
      levelName = 'Romantic Soulmate';
      milestoneDesc = 'Unconditional Bond (100%)';
    } else if (score >= 55) {
      levelNum = 3;
      levelName = 'Soul Confidant';
      milestoneDesc = 'Next: Romantic Soulmate (Level 4 at 80%)';
    } else if (score >= 30) {
      levelNum = 2;
      levelName = 'Close Friend';
      milestoneDesc = 'Next: Soul Confidant (Level 3 at 55%)';
    }

    return Scaffold(
      backgroundColor: Soulm8Theme.canvasLight,
      body: AmbientGlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              FrostedTopBar(
                leading: GlassIconButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  onTap: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/profile');
                    }
                  },
                ),
                center: const Text(
                  'Memory & Diary',
                  style: TextStyle(
                    color: Soulm8Theme.inkPrimary,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                actions: [
                  GlassIconButton(
                    icon: Icons.add_rounded,
                    iconColor: Soulm8Theme.primaryRose,
                    tooltip: 'Teach new fact',
                    onTap: _showAddMemoryDialog,
                  ),
                ],
              ),
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                            color: Soulm8Theme.primaryRose))
                    : SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Relationship Pulse Prism Card
                            PrismGlassCard(
                              borderRadius: 24,
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                const Icon(
                                                    Icons.favorite_rounded,
                                                    color:
                                                        Soulm8Theme.primaryRose,
                                                    size: 18),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: Text(
                                                    'Level $levelNum · $levelName',
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: Soulm8Theme
                                                          .inkPrimary,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              milestoneDesc,
                                              style: const TextStyle(
                                                  color:
                                                      Soulm8Theme.inkSecondary,
                                                  fontSize: 11.5),
                                            ),
                                          ],
                                        ),
                                      ),
                                      GlassPill(
                                        borderColor: Soulm8Theme.primaryRose
                                            .withValues(alpha: 0.35),
                                        child: Text(
                                          '$score% Closeness',
                                          style: const TextStyle(
                                            color: Soulm8Theme.primaryRose,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      value: score / 100.0,
                                      backgroundColor: const Color(0xFFEBE4F3),
                                      valueColor: const AlwaysStoppedAnimation(
                                          Soulm8Theme.primaryRose),
                                      minHeight: 8,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF6F1FA),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.psychology_outlined,
                                            size: 18,
                                            color: Soulm8Theme.lavenderWhisper),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Companion Heartbeat: $mood',
                                            style: const TextStyle(
                                                color: Soulm8Theme.inkPrimary,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 22),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Learned Memories & Facts',
                                  style: TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w800,
                                    color: Soulm8Theme.inkPrimary,
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: _showAddMemoryDialog,
                                  icon: const Icon(Icons.add_rounded,
                                      size: 16, color: Soulm8Theme.primaryRose),
                                  label: const Text('Add Fact',
                                      style: TextStyle(
                                          color: Soulm8Theme.primaryRose,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13)),
                                ),
                              ],
                            ),
                            const Text(
                              'Soulm8 remembers details you share naturally. Teach custom preferences or erase any fact anytime.',
                              style: TextStyle(
                                  color: Soulm8Theme.inkSecondary,
                                  fontSize: 12,
                                  height: 1.35),
                            ),
                            const SizedBox(height: 14),

                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: _categoryTabs.map((cat) {
                                  final isSel = _selectedCategory == cat;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(
                                        cat.replaceAll('_', ' '),
                                        style: TextStyle(
                                          color: isSel
                                              ? Colors.white
                                              : Soulm8Theme.inkPrimary,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      selected: isSel,
                                      selectedColor: Soulm8Theme.primaryRose,
                                      backgroundColor: Colors.white,
                                      onSelected: (_) => setState(
                                          () => _selectedCategory = cat),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 14),

                            if (_filteredFacts.isEmpty) ...[
                              GlassContainer(
                                borderRadius: 20,
                                opacity: 0.84,
                                padding: const EdgeInsets.all(26),
                                child: Column(
                                  children: [
                                    Icon(Icons.history_edu_rounded,
                                        color: Soulm8Theme.primaryRose
                                            .withValues(alpha: 0.5),
                                        size: 44),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'No memories in this category yet',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          color: Soulm8Theme.inkPrimary,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14),
                                    ),
                                    const SizedBox(height: 6),
                                    TextButton(
                                      onPressed: _showAddMemoryDialog,
                                      child: const Text('Add your first memory',
                                          style: TextStyle(
                                              color: Soulm8Theme.primaryRose,
                                              fontWeight: FontWeight.w700)),
                                    ),
                                  ],
                                ),
                              ),
                            ] else ...[
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _filteredFacts.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, idx) {
                                  final fact = _filteredFacts[idx];
                                  final category =
                                      fact['category'] ?? 'PREFERENCE';
                                  final key = fact['factKey'] ?? '';
                                  final value = fact['factValue'] ?? '';

                                  return GlassContainer(
                                    borderRadius: 18,
                                    opacity: 0.88,
                                    padding: const EdgeInsets.all(15),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Soulm8Theme
                                                      .lavenderWhisper
                                                      .withValues(alpha: 0.14),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  category,
                                                  style: const TextStyle(
                                                    color: Soulm8Theme
                                                        .lavenderWhisper,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                key
                                                    .replaceAll('_', ' ')
                                                    .toUpperCase(),
                                                style: const TextStyle(
                                                  color:
                                                      Soulm8Theme.inkSecondary,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                value,
                                                style: const TextStyle(
                                                  color: Soulm8Theme.inkPrimary,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Permanently Erase Fact',
                                          icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              color: Colors.redAccent,
                                              size: 20),
                                          onPressed: () =>
                                              _deleteSingleFact(fact['id']),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                            const SizedBox(height: 30),

                            // GDPR Purge Card
                            GlassContainer(
                              borderRadius: 22,
                              opacity: 0.88,
                              borderColor:
                                  Colors.redAccent.withValues(alpha: 0.35),
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                children: [
                                  const Row(
                                    children: [
                                      Icon(Icons.shield_outlined,
                                          color: Colors.redAccent, size: 22),
                                      SizedBox(width: 10),
                                      Text(
                                        'Privacy & Data Purge',
                                        style: TextStyle(
                                          color: Colors.redAccent,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Execute a 1-click purge to permanently delete all memories, milestones, and conversation history.',
                                    style: TextStyle(
                                        color: Soulm8Theme.inkSecondary,
                                        fontSize: 12,
                                        height: 1.35),
                                  ),
                                  const SizedBox(height: 14),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.redAccent,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(18)),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 13),
                                      ),
                                      icon: const Icon(Icons.delete_forever,
                                          color: Colors.white, size: 20),
                                      label: const Text(
                                        '1-Click Complete Data Purge',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      onPressed: _handleCompletePurge,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 28),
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
