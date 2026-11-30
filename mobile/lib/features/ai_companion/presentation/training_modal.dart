import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../../core/widgets/soul_button.dart';
import '../../../core/widgets/soul_text_field.dart';

class TrainingModal extends StatefulWidget {
  final String companionName;

  const TrainingModal({super.key, required this.companionName});

  static Future<void> show(BuildContext context, String companionName) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TrainingModal(companionName: companionName),
    );
  }

  @override
  State<TrainingModal> createState() => _TrainingModalState();
}

class _TrainingModalState extends State<TrainingModal>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  bool _isSaving = false;
  List<dynamic> _examples = [];
  String? _errorMessage;

  final _userPromptController = TextEditingController();
  final _companionReplyController = TextEditingController();
  final _bulkTextController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchExamples();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _userPromptController.dispose();
    _companionReplyController.dispose();
    _bulkTextController.dispose();
    super.dispose();
  }

  Future<void> _fetchExamples() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiClient.client.get(ApiConstants.aiTraining);
      if (response.statusCode == 200) {
        final data = response.data;
        if (!mounted) return;
        setState(() {
          _examples = data['examples'] ?? [];
          _isLoading = false;
        });
      } else {
        if (!mounted) return;
        setState(() {
          _errorMessage = 'Could not load examples';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Connection error while loading training samples';
        _isLoading = false;
      });
    }
  }

  Future<void> _addSingleExample() async {
    final userText = _userPromptController.text.trim();
    final compText = _companionReplyController.text.trim();

    if (userText.isEmpty || compText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please fill both User message & Companion reply')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final response = await ApiClient.client.post(
        ApiConstants.aiTraining,
        data: {'user': userText, 'companion': compText},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _userPromptController.clear();
        _companionReplyController.clear();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text('✨ ${widget.companionName} learned this new dialogue!'),
            ),
          );
          _tabController.animateTo(0);
          _fetchExamples();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save dialogue: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _uploadBulk() async {
    final rawText = _bulkTextController.text.trim();
    if (rawText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please paste conversation examples first')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      dynamic payload;
      if (rawText.startsWith('[') && rawText.endsWith(']')) {
        try {
          payload = {'examples': jsonDecode(rawText)};
        } catch (_) {
          payload = {'text': rawText};
        }
      } else {
        payload = {'text': rawText};
      }

      final response = await ApiClient.client.post(
        ApiConstants.aiTraining,
        data: payload,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final added = response.data['addedCount'] ?? 1;
        _bulkTextController.clear();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('🚀 Successfully trained with $added examples!'),
            ),
          );
          _tabController.animateTo(0);
          _fetchExamples();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bulk parse failed: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteExample(String id) async {
    try {
      final response =
          await ApiClient.client.delete('${ApiConstants.aiTraining}/$id');
      if (response.statusCode == 200 && mounted) {
        setState(() {
          _examples.removeWhere((item) => item['id'] == id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dialogue example removed.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not remove example: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: GlassContainer(
        borderRadius: 30,
        opacity: 0.94,
        blurSigma: 26,
        margin: const EdgeInsets.fromLTRB(10, 48, 10, 10),
        padding: const EdgeInsets.only(top: 12),
        child: SizedBox(
          height: screenHeight * 0.78,
          child: Column(
            children: [
              // Handle
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Soulm8Theme.inkSecondary.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 14),

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    const IridescentGlassOrb(size: 36, animate: false),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Train ${widget.companionName}\'s Tone & Style',
                            style: const TextStyle(
                              color: Soulm8Theme.inkPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const Text(
                            'Teach custom phrasing from real dialogue examples',
                            style: TextStyle(
                              color: Soulm8Theme.inkSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GlassIconButton(
                      icon: Icons.close_rounded,
                      size: 36,
                      onTap: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Frosted Tab Bar
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Soulm8Theme.cardSurfaceLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Soulm8Theme.hairlineBorder),
                ),
                child: TabBar(
                  controller: _tabController,
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    gradient: Soulm8Theme.roseGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Soulm8Theme.primaryRose.withValues(alpha: 0.22),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: Soulm8Theme.inkSecondary,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                  tabs: [
                    Tab(text: 'Learned (${_examples.length})'),
                    const Tab(text: 'Upload Dialogues'),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Tab Views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildLearnedExamplesTab(),
                    _buildUploadTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLearnedExamplesTab() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Soulm8Theme.primaryRose),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.redAccent),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              SoulButton(
                text: 'Retry',
                icon: Icons.refresh_rounded,
                onPressed: _fetchExamples,
              ),
            ],
          ),
        ),
      );
    }

    if (_examples.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: GlassContainer(
            borderRadius: 24,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const IridescentGlassOrb(size: 56, animate: true),
                const SizedBox(height: 14),
                const Text(
                  'No training examples yet',
                  style: TextStyle(
                    color: Soulm8Theme.inkPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Switch to "Upload Dialogues" to add custom examples.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Soulm8Theme.inkSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                SoulButton(
                  text: 'Add Examples',
                  onPressed: () => _tabController.animateTo(1),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      itemCount: _examples.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        final ex = _examples[idx];
        final id = ex['id']?.toString() ?? '';
        final userText = ex['user']?.toString() ?? '';
        final compText = ex['companion']?.toString() ?? '';

        return GlassContainer(
          borderRadius: 20,
          opacity: 0.85,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GlassPill(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    tintColor: Soulm8Theme.aquaGlass.withValues(alpha: 0.14),
                    borderColor: Soulm8Theme.aquaGlass.withValues(alpha: 0.3),
                    child: const Text(
                      'You said',
                      style: TextStyle(
                        color: Soulm8Theme.inkPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _deleteExample(id),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 19,
                      color: Soulm8Theme.inkSecondary.withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                userText,
                style: const TextStyle(
                  color: Soulm8Theme.inkPrimary,
                  fontSize: 13.5,
                  height: 1.35,
                ),
              ),
              const Divider(height: 18, color: Soulm8Theme.hairlineBorder),
              Text(
                '💖 ${widget.companionName}:',
                style: const TextStyle(
                  color: Soulm8Theme.orchidDeep,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                compText,
                style: const TextStyle(
                  color: Soulm8Theme.inkPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  height: 1.35,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUploadTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassContainer(
            borderRadius: 22,
            opacity: 0.85,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Quick Dialogue Pair',
                  style: TextStyle(
                    color: Soulm8Theme.inkPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 12),
                SoulTextField(
                  controller: _userPromptController,
                  labelText: 'When you say...',
                  hintText: 'e.g. Missed you today...',
                  prefixIcon: Icons.chat_bubble_outline_rounded,
                ),
                const SizedBox(height: 12),
                SoulTextField(
                  controller: _companionReplyController,
                  labelText: 'How ${widget.companionName} should reply',
                  hintText: 'Warm, personal reply style...',
                  prefixIcon: Icons.favorite_border_rounded,
                ),
                const SizedBox(height: 16),
                SoulButton(
                  text: 'Add Dialogue',
                  icon: Icons.add_circle_outline_rounded,
                  isLoading: _isSaving,
                  onPressed: _isSaving ? null : _addSingleExample,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          PrismGlassCard(
            borderRadius: 22,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Bulk Upload Conversation Script',
                  style: TextStyle(
                    color: Soulm8Theme.inkPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Paste lines formatted as "User: ... / ${widget.companionName}: ..." or JSON array:',
                  style: const TextStyle(
                    color: Soulm8Theme.inkSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Soulm8Theme.hairlineBorder),
                  ),
                  child: TextField(
                    controller: _bulkTextController,
                    maxLines: 6,
                    style: const TextStyle(
                      color: Soulm8Theme.inkPrimary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                    decoration: const InputDecoration(
                      hintText:
                          'User: Hey what are you wearing?\nMira: Just got out of the shower in a soft silk robe...',
                      hintStyle: TextStyle(
                        color: Soulm8Theme.inkSecondary,
                        fontSize: 12.5,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(14),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SoulButton(
                  text: _isSaving
                      ? 'Training...'
                      : 'Teach ${widget.companionName} Now 🚀',
                  isLoading: _isSaving,
                  onPressed: _isSaving ? null : _uploadBulk,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
