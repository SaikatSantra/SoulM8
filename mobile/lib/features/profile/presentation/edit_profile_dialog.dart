import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme.dart';
import '../../../core/utils/media_picker_helper.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../../core/widgets/soul_button.dart';
import '../../../core/widgets/soul_text_field.dart';
import '../../auth/presentation/auth_controller.dart';

class EditProfileDialog extends ConsumerStatefulWidget {
  final Map<String, dynamic>? currentUser;

  const EditProfileDialog({super.key, required this.currentUser});

  @override
  ConsumerState<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends ConsumerState<EditProfileDialog> {
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  late TextEditingController _avatarUrlController;
  late String _selectedAvatarUrl;
  bool _isSaving = false;
  bool _isUploading = false;

  final List<String> _avatarPresets = [
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=400&q=80',
    'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?auto=format&fit=crop&w=400&q=80',
    'https://api.dicebear.com/7.x/bottts/svg?seed=Soulm8Lover',
    'https://api.dicebear.com/7.x/bottts/svg?seed=Stargazer',
  ];

  @override
  void initState() {
    super.initState();
    final user = widget.currentUser;
    _nameController = TextEditingController(text: user?['displayName'] ?? '');
    _bioController = TextEditingController(text: user?['bio'] ?? '');
    _selectedAvatarUrl = user?['avatarUrl'] ?? _avatarPresets[0];
    _avatarUrlController = TextEditingController(text: _selectedAvatarUrl);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _avatarUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatarFromMobile() async {
    setState(() => _isUploading = true);
    try {
      final uploadedUrl =
          await MediaPickerHelper.pickAndUploadImage(folder: 'avatars');
      if (uploadedUrl != null && mounted) {
        setState(() {
          _selectedAvatarUrl = uploadedUrl;
          _avatarUrlController.text = uploadedUrl;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Avatar uploaded from mobile! ✨'),
            backgroundColor: Soulm8Theme.primaryRose,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Upload failed: $e'),
              backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _saveProfile() async {
    final newName = _nameController.text.trim();
    if (newName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Display name cannot be empty')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final success = await ref.read(authControllerProvider.notifier).updateProfile(
          displayName: newName,
          bio: _bioController.text.trim(),
          avatarUrl: _avatarUrlController.text.trim().isNotEmpty
              ? _avatarUrlController.text.trim()
              : _selectedAvatarUrl,
        );

    setState(() => _isSaving = false);

    if (success && mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✨ Profile updated successfully!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: GlassContainer(
        borderRadius: 28,
        blurSigma: 24,
        opacity: 0.94,
        borderColor: Colors.white,
        padding: const EdgeInsets.all(22),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Edit Your Profile',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Soulm8Theme.inkPrimary,
                    ),
                  ),
                  GlassIconButton(
                    icon: Icons.close_rounded,
                    size: 34,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    InkWell(
                      onTap: _isUploading ? null : _pickAvatarFromMobile,
                      borderRadius: BorderRadius.circular(46),
                      child: CircleAvatar(
                        radius: 44,
                        backgroundColor:
                            Soulm8Theme.primaryRose.withValues(alpha: 0.14),
                        backgroundImage: NetworkImage(_selectedAvatarUrl),
                        onBackgroundImageError: (_, __) {},
                        child: _isUploading
                            ? const CircularProgressIndicator(
                                color: Soulm8Theme.primaryRose, strokeWidth: 2)
                            : (_selectedAvatarUrl.isEmpty
                                ? const Icon(Icons.person,
                                    color: Soulm8Theme.primaryRose, size: 40)
                                : null),
                      ),
                    ),
                    InkWell(
                      onTap: _isUploading ? null : _pickAvatarFromMobile,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          gradient: Soulm8Theme.roseGradient,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: const Icon(Icons.camera_alt_rounded,
                            color: Colors.white, size: 15),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton.icon(
                  onPressed: _isUploading ? null : _pickAvatarFromMobile,
                  icon: const Icon(Icons.photo_library_rounded,
                      size: 16, color: Soulm8Theme.primaryRose),
                  label: const Text(
                    'Upload Photo from Mobile Gallery',
                    style: TextStyle(
                        color: Soulm8Theme.primaryRose,
                        fontSize: 13,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              const Text(
                'Choose Avatar Preset',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Soulm8Theme.inkPrimary),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _avatarPresets.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final preset = _avatarPresets[idx];
                    final isSelected = _selectedAvatarUrl == preset;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedAvatarUrl = preset;
                          _avatarUrlController.text = preset;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? Soulm8Theme.primaryRose
                                : Soulm8Theme.hairlineBorder,
                            width: isSelected ? 2.8 : 1,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 23,
                          backgroundImage: NetworkImage(preset),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),

              SoulTextField(
                controller: _avatarUrlController,
                hintText: 'https://...',
                labelText: 'Or Paste Custom Image URL',
                prefixIcon: Icons.link_rounded,
                onChanged: (val) {
                  if (val.trim().isNotEmpty) {
                    setState(() => _selectedAvatarUrl = val.trim());
                  }
                },
              ),
              const SizedBox(height: 14),
              SoulTextField(
                controller: _nameController,
                hintText: 'Your display name',
                labelText: 'Display Name',
                prefixIcon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: 14),
              SoulTextField(
                controller: _bioController,
                hintText: 'A short note about you...',
                labelText: 'Bio / Sanctuary Note',
                prefixIcon: Icons.edit_note_rounded,
              ),
              const SizedBox(height: 22),

              SoulButton(
                text: 'Save Changes',
                isLoading: _isSaving,
                onPressed: _saveProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
