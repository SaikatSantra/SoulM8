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
  late TextEditingController _ageController;
  late String _selectedGender;
  String? _selectedAvatarUrl;
  bool _isSaving = false;
  bool _isUploading = false;

  static String? _normalizeUrl(String? url) {
    if (url == null || url.trim().isEmpty) return null;
    final clean = url.trim();
    if (clean.startsWith('http://localhost:5000')) {
      return '${ApiConstants.socketUrl}${clean.substring('http://localhost:5000'.length)}';
    }
    if (clean.startsWith('/')) {
      return '${ApiConstants.socketUrl}$clean';
    }
    return clean;
  }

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
    _ageController = TextEditingController(
      text: (profile['age'] ?? 23).toString(),
    );
    _selectedAvatarUrl = _normalizeUrl(profile['avatarUrl']?.toString());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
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
            content: Text('Companion photo uploaded! 💕'),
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

    final ageText = _ageController.text.trim();
    final parsedAge = int.tryParse(ageText);
    if (parsedAge == null || parsedAge < 18 || parsedAge > 99) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an age between 18 and 99')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await _repository.updateCompanionProfile(
        name: name,
        age: parsedAge,
        gender: _selectedGender,
        avatarUrl: _selectedAvatarUrl ?? '',
      );

      ref.read(authControllerProvider.notifier).checkInitialAuth();
      widget.onUpdated?.call();

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Updated $name (Age $parsedAge) 💕'),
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
                  const Expanded(
                    child: Row(
                      children: [
                        IridescentGlassOrb(size: 32, animate: false),
                        SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Customize Companion',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Soulm8Theme.inkPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              Text(
                                'Photo, name, age & persona',
                                style: TextStyle(
                                  color: Soulm8Theme.inkSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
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
              const SizedBox(height: 22),

              // Custom Avatar Preview & Upload
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    GestureDetector(
                      onTap: _isUploading ? null : _pickCustomAvatar,
                      child: Container(
                        padding: const EdgeInsets.all(3.5),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: Soulm8Theme.roseGradient,
                        ),
                        child: CircleAvatar(
                          radius: 48,
                          backgroundColor: Colors.white,
                          backgroundImage: (_selectedAvatarUrl != null &&
                                  _selectedAvatarUrl!.isNotEmpty)
                              ? CachedNetworkImageProvider(_selectedAvatarUrl!)
                              : null,
                          child: (_selectedAvatarUrl == null ||
                                  _selectedAvatarUrl!.isEmpty)
                              ? const IridescentGlassOrb(
                                  size: 56,
                                  animate: false,
                                )
                              : null,
                        ),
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

              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: _isUploading ? null : _pickCustomAvatar,
                    icon: const Icon(
                      Icons.add_photo_alternate_outlined,
                      color: Soulm8Theme.primaryRose,
                      size: 18,
                    ),
                    label: Text(
                      _isUploading
                          ? 'Uploading...'
                          : 'Choose Image from Gallery',
                      style: const TextStyle(
                        color: Soulm8Theme.orchidDeep,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  if (_selectedAvatarUrl != null &&
                      _selectedAvatarUrl!.isNotEmpty)
                    TextButton(
                      onPressed: _isUploading
                          ? null
                          : () => setState(() => _selectedAvatarUrl = null),
                      child: const Text(
                        'Remove Photo',
                        style: TextStyle(
                          color: Soulm8Theme.inkSecondary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              // Companion Name Input
              SoulTextField(
                controller: _nameController,
                labelText: 'Companion Name',
                hintText: 'e.g. Mira, Kabir, Aria...',
                prefixIcon: Icons.favorite_outline_rounded,
              ),
              const SizedBox(height: 14),

              // Companion Age Input
              SoulTextField(
                controller: _ageController,
                labelText: 'Companion Age',
                hintText: 'e.g. 23',
                prefixIcon: Icons.cake_outlined,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 18),

              // Gender Acting Persona Selector
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  'Partner Gender Persona',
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
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _genderButton(
                      gender: 'male',
                      label: 'Boy 👨',
                      defaultName: 'Kabir',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _genderButton(
                      gender: 'transgender',
                      label: 'Trans 🏳️‍⚧️',
                      defaultName: 'Aria',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              SoulButton(
                text: 'Save Companion Profile',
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
