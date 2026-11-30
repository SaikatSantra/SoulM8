import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../app/theme.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/utils/media_picker_helper.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../../core/widgets/soul_button.dart';
import '../../../core/widgets/soul_text_field.dart';
import '../data/ai_companion_repository.dart';
import '../../auth/presentation/auth_controller.dart';

class CompanionSettingsDialog extends ConsumerStatefulWidget {
  final Map<String, dynamic>? initialProfile;
  final VoidCallback? onUpdated;

  const CompanionSettingsDialog({
    super.key,
    this.initialProfile,
    this.onUpdated,
  });

  static Future<void> show(
    BuildContext context, {
    Map<String, dynamic>? initialProfile,
    VoidCallback? onUpdated,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CompanionSettingsDialog(
        initialProfile: initialProfile,
        onUpdated: onUpdated,
      ),
    );
  }

  @override
  ConsumerState<CompanionSettingsDialog> createState() =>
      _CompanionSettingsDialogState();
}

class _CompanionSettingsDialogState
    extends ConsumerState<CompanionSettingsDialog> {
  final AICompanionRepository _repository = AICompanionRepository();

  late TextEditingController _nameController;
  late String _selectedGender;
  String? _selectedAvatarUrl;
  bool _isSaving = false;
  bool _isUploading = false;

  static String _modelUrl(String filename) =>
      '${ApiConstants.socketUrl}/models/$filename';

  static String _normalizeUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    if (url.startsWith('http://localhost:5000')) {
      return '${ApiConstants.socketUrl}${url.substring('http://localhost:5000'.length)}';
    }
    if (url.startsWith('/')) {
      return '${ApiConstants.socketUrl}$url';
    }
    return url;
  }

  List<Map<String, String>> get _avatarPresets => [
        {
          'label': 'Midnight Saree',
          'url': _modelUrl('mira_black_saree.jpg'),
          'gender': 'female',
        },
        {
          'label': 'Festive Saree',
          'url': _modelUrl('mira_traditional_saree.jpg'),
          'gender': 'female',
        },
        {
          'label': 'Crimson Lace',
          'url': _modelUrl('mira_red_lace_nighty.jpg'),
          'gender': 'female',
        },
        {
          'label': 'Dreamy White',
          'url': _modelUrl('mira_white_lace_nighty.jpg'),
          'gender': 'female',
        },
        {
          'label': 'Handsome Kabir',
          'url': _modelUrl('kabir_male_model.jpg'),
          'gender': 'male',
        },
        {
          'label': 'Royal Kurta',
          'url': _modelUrl('kabir_traditional_kurta.jpg'),
          'gender': 'male',
        },
        {
          'label': 'Casual Evening',
          'url': _modelUrl('kabir_casual_shirt.jpg'),
          'gender': 'male',
        },
        {
          'label': 'Aria Glam',
          'url': _modelUrl('foreign_female_model.jpg'),
          'gender': 'transgender',
        },
      ];

  @override
  void initState() {
    super.initState();
    final profile = widget.initialProfile ?? {};
    _selectedGender =
        (profile['gender'] ?? 'female').toString().toLowerCase();
    final defaultName = _selectedGender == 'male'
        ? 'Kabir'
        : (_selectedGender == 'transgender' ? 'Aria' : 'Mira');
    _nameController = TextEditingController(text: profile['name'] ?? defaultName);
    final rawAvatar = _normalizeUrl(profile['avatarUrl']?.toString());
    _selectedAvatarUrl =
        rawAvatar.isNotEmpty ? rawAvatar : _getDefaultAvatarForGender(_selectedGender);
  }

  String _getDefaultAvatarForGender(String gender) {
    if (gender == 'male') return _modelUrl('kabir_male_model.jpg');
    if (gender == 'transgender') return _modelUrl('foreign_female_model.jpg');
    return _modelUrl('mira_traditional_saree.jpg');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickCustomAvatar() async {
    setState(() => _isUploading = true);
    try {
      final uploadedUrl =
          await MediaPickerHelper.pickAndUploadImage(folder: 'avatars');
      if (uploadedUrl != null && mounted) {
        setState(() {
          _selectedAvatarUrl = _normalizeUrl(uploadedUrl);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Avatar uploaded successfully! 💕'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _saveSettings() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please give your companion a name')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await _repository.updateCompanionProfile(
        name: name,
        gender: _selectedGender,
        avatarUrl: _selectedAvatarUrl,
      );

      ref.read(authControllerProvider.notifier).checkInitialAuth();
      widget.onUpdated?.call();

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Updated to $name ($_selectedGender) 💕'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Update failed: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: GlassContainer(
        borderRadius: 30,
        opacity: 0.92,
        blurSigma: 26,
        margin: const EdgeInsets.fromLTRB(10, 40, 10, 10),
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Soulm8Theme.inkSecondary.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      IridescentGlassOrb(size: 32, animate: false),
                      SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Customize Companion',
                            style: TextStyle(
                              color: Soulm8Theme.inkPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            'Name, acting persona & portrait',
                            style: TextStyle(
                              color: Soulm8Theme.inkSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GlassIconButton(
                    icon: Icons.close_rounded,
                    size: 36,
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Avatar Preview & Custom Upload
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: Soulm8Theme.roseGradient,
                      ),
                      child: CircleAvatar(
                        radius: 44,
                        backgroundColor: Colors.white,
                        backgroundImage: (_selectedAvatarUrl != null &&
                                _selectedAvatarUrl!.isNotEmpty)
                            ? CachedNetworkImageProvider(_selectedAvatarUrl!)
                            : null,
                        child: (_selectedAvatarUrl == null ||
                                _selectedAvatarUrl!.isEmpty)
                            ? const Icon(
                                Icons.person_rounded,
                                size: 40,
                                color: Soulm8Theme.inkSecondary,
                              )
                            : null,
                      ),
                    ),
                    GestureDetector(
                      onTap: _isUploading ? null : _pickCustomAvatar,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: Soulm8Theme.roseGradient,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: _isUploading
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.camera_alt_rounded,
                                size: 15,
                                color: Colors.white,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              Center(
                child: TextButton.icon(
                  onPressed: _isUploading ? null : _pickCustomAvatar,
                  icon: const Icon(
                    Icons.add_photo_alternate_outlined,
                    color: Soulm8Theme.primaryRose,
                    size: 18,
                  ),
                  label: Text(
                    _isUploading
                        ? 'Uploading...'
                        : 'Upload Photo from Mobile Gallery',
                    style: const TextStyle(
                      color: Soulm8Theme.orchidDeep,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Companion Name Input
              SoulTextField(
                controller: _nameController,
                labelText: 'Companion Name',
                hintText: 'e.g. Mira, Kabir, Aria...',
                prefixIcon: Icons.favorite_outline_rounded,
              ),
              const SizedBox(height: 18),

              // Gender Acting Persona Selector
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  'Partner Gender Persona (AI Strictly Acts Like This)',
                  style: TextStyle(
                    color: Soulm8Theme.inkPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _genderButton(
                      gender: 'female',
                      label: 'Girl 👩',
                      defaultName: 'Mira',
                      defaultAvatar: _modelUrl('mira_traditional_saree.jpg'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _genderButton(
                      gender: 'male',
                      label: 'Boy 👨',
                      defaultName: 'Kabir',
                      defaultAvatar: _modelUrl('kabir_male_model.jpg'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _genderButton(
                      gender: 'transgender',
                      label: 'Trans 🏳️‍⚧️',
                      defaultName: 'Aria',
                      defaultAvatar: _modelUrl('foreign_female_model.jpg'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Preset Gallery Portraits
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 10),
                child: Text(
                  'Or Select a Preset Look',
                  style: TextStyle(
                    color: Soulm8Theme.inkPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _avatarPresets.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final item = _avatarPresets[index];
                    final isSelected = _selectedAvatarUrl == item['url'];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedAvatarUrl = item['url'];
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 78,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: isSelected
                              ? Soulm8Theme.primaryRose.withValues(alpha: 0.12)
                              : Colors.white.withValues(alpha: 0.72),
                          border: Border.all(
                            color: isSelected
                                ? Soulm8Theme.primaryRose
                                : Soulm8Theme.hairlineBorder,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(11),
                                child: CachedNetworkImage(
                                  imageUrl: item['url']!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item['label']!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isSelected
                                    ? Soulm8Theme.orchidDeep
                                    : Soulm8Theme.inkSecondary,
                                fontSize: 10,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),

              SoulButton(
                text: 'Save Persona & Appearance',
                icon: Icons.check_circle_rounded,
                isLoading: _isSaving,
                onPressed: _isSaving ? null : _saveSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _genderButton({
    required String gender,
    required String label,
    required String defaultName,
    required String defaultAvatar,
  }) {
    final isSelected = _selectedGender == gender;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedGender = gender;
          if (_nameController.text == 'Mira' ||
              _nameController.text == 'Kabir' ||
              _nameController.text == 'Aria' ||
              _nameController.text.isEmpty) {
            _nameController.text = defaultName;
          }
          _selectedAvatarUrl = defaultAvatar;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
        decoration: BoxDecoration(
          gradient: isSelected ? Soulm8Theme.roseGradient : null,
          color: isSelected ? null : Colors.white.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? Colors.transparent : Soulm8Theme.hairlineBorder,
            width: 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Soulm8Theme.primaryRose.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Soulm8Theme.inkPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
        ),
      ),
    );
  }
}
