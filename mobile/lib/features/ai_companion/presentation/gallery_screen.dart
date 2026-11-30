import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../app/theme.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/widgets/glass_widgets.dart';
import '../../../core/widgets/soul_button.dart';
import 'ai_chat_controller.dart';

class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key});

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
  bool _isLoading = true;
  List<dynamic> _photos = [];
  String _selectedCategory = 'ALL';

  final List<Map<String, String>> _categories = [
    {'id': 'ALL', 'label': 'All Moments 📸'},
    {'id': 'TRADITIONAL', 'label': 'Traditional & Saree 🥻'},
    {'id': 'CASUAL', 'label': 'Cozy & Casual ☕'},
    {'id': 'NIGHTWEAR', 'label': 'Nightwear & Bedtime 🌙'},
    {'id': 'PORTRAIT', 'label': 'Portraits & Smiles ✨'},
  ];

  @override
  void initState() {
    super.initState();
    _loadGallery();
  }

  String _resolveUrl(String rawUrl) {
    if (rawUrl.startsWith('http://localhost:5000')) {
      return '${ApiConstants.socketUrl}${rawUrl.substring('http://localhost:5000'.length)}';
    }
    if (rawUrl.startsWith('/')) {
      return '${ApiConstants.socketUrl}$rawUrl';
    }
    return rawUrl;
  }

  Future<void> _loadGallery() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(aiCompanionRepositoryProvider);
      final list = await repo.getGallery();
      if (!mounted) return;
      setState(() {
        _photos = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load gallery: $e')),
      );
    }
  }

  List<dynamic> get _filteredPhotos {
    if (_selectedCategory == 'ALL') return _photos;
    return _photos
        .where((p) =>
            (p['category']?.toString().toUpperCase() ?? '') ==
            _selectedCategory)
        .toList();
  }

  void _openPhotoDetail(Map<String, dynamic> photo) {
    final url = _resolveUrl(photo['url']?.toString() ?? '');
    final caption = photo['caption']?.toString() ?? 'Soulm8 Moment';
    final category = photo['category']?.toString() ?? '';

    showDialog(
      context: context,
      barrierColor: const Color(0xFF171422).withValues(alpha: 0.55),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: PrismGlassCard(
          borderRadius: 28,
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (category.isNotEmpty)
                    GlassPill(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      tintColor: Soulm8Theme.primaryRose.withValues(alpha: 0.12),
                      borderColor:
                          Soulm8Theme.primaryRose.withValues(alpha: 0.28),
                      child: Text(
                        category.toUpperCase(),
                        style: const TextStyle(
                          color: Soulm8Theme.orchidDeep,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                  GlassIconButton(
                    icon: Icons.close_rounded,
                    size: 36,
                    onTap: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.56,
                  ),
                  child: CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.cover,
                    placeholder: (context, _) => const SizedBox(
                      height: 260,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Soulm8Theme.primaryRose,
                        ),
                      ),
                    ),
                    errorWidget: (context, _, _) => const SizedBox(
                      height: 240,
                      child: Center(
                        child: Icon(
                          Icons.broken_image_rounded,
                          color: Soulm8Theme.inkSecondary,
                          size: 48,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  caption,
                  style: const TextStyle(
                    color: Soulm8Theme.inkPrimary,
                    fontSize: 15,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SoulButton(
                      text: 'Favorite',
                      icon: Icons.favorite_rounded,
                      onPressed: () {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Photo added to favorites! 💕'),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SoulButton(
                      text: 'Close',
                      isGlassySecondary: true,
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photos = _filteredPhotos;

    return Scaffold(
      backgroundColor: Soulm8Theme.canvasLight,
      body: AmbientGlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              FrostedTopBar(
                leading: GlassIconButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  tooltip: 'Back',
                  onTap: () => Navigator.of(context).pop(),
                ),
                center: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IridescentGlassOrb(size: 28, animate: false),
                    SizedBox(width: 8),
                    Text(
                      'Moments & Gallery',
                      style: TextStyle(
                        color: Soulm8Theme.inkPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
                actions: [
                  GlassIconButton(
                    icon: Icons.refresh_rounded,
                    tooltip: 'Refresh Gallery',
                    onTap: _loadGallery,
                  ),
                ],
              ),

              // Frosted Category Filter Pills
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                  children: _categories.map((cat) {
                    final isSelected = _selectedCategory == cat['id'];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _selectedCategory = cat['id']!),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Soulm8Theme.inkPrimary
                                : Colors.white.withValues(alpha: 0.78),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isSelected
                                  ? Soulm8Theme.inkPrimary
                                  : Colors.white,
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF9368B7)
                                    .withValues(alpha: isSelected ? 0.16 : 0.06),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              cat['label']!,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Soulm8Theme.inkPrimary,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 6),

              // Gallery Grid
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Soulm8Theme.primaryRose,
                        ),
                      )
                    : photos.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: GlassContainer(
                                borderRadius: 26,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 26, vertical: 30),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const IridescentGlassOrb(
                                        size: 62, animate: true),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'No moments captured here yet',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Soulm8Theme.inkPrimary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Ask for a photo inside chat or browse all captured looks.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Soulm8Theme.inkSecondary,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    SoulButton(
                                      text: 'View All Moments',
                                      icon: Icons.restore_rounded,
                                      onPressed: () => setState(
                                          () => _selectedCategory = 'ALL'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadGallery,
                            color: Soulm8Theme.primaryRose,
                            child: GridView.builder(
                              padding:
                                  const EdgeInsets.fromLTRB(18, 10, 18, 28),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 14,
                                crossAxisSpacing: 14,
                                childAspectRatio: 0.74,
                              ),
                              itemCount: photos.length,
                              itemBuilder: (context, index) {
                                final photo =
                                    photos[index] as Map<String, dynamic>;
                                final url =
                                    _resolveUrl(photo['url']?.toString() ?? '');
                                final caption =
                                    photo['caption']?.toString() ?? '';

                                return GestureDetector(
                                  onTap: () => _openPhotoDetail(photo),
                                  child: GlassContainer(
                                    borderRadius: 22,
                                    opacity: 0.84,
                                    padding: const EdgeInsets.all(6),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(17),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          CachedNetworkImage(
                                            imageUrl: url,
                                            fit: BoxFit.cover,
                                            placeholder: (ctx, _) => Container(
                                              color: Soulm8Theme
                                                  .cardSurfaceLight,
                                              child: const Center(
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color:
                                                      Soulm8Theme.primaryRose,
                                                ),
                                              ),
                                            ),
                                            errorWidget: (ctx, _, _) =>
                                                Container(
                                              color: Soulm8Theme
                                                  .cardSurfaceLight,
                                              child: const Icon(
                                                Icons.broken_image_rounded,
                                                color:
                                                    Soulm8Theme.inkSecondary,
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            bottom: 6,
                                            left: 6,
                                            right: 6,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 7),
                                              decoration: BoxDecoration(
                                                color: Colors.white
                                                    .withValues(alpha: 0.88),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: Colors.white,
                                                  width: 1,
                                                ),
                                              ),
                                              child: Text(
                                                caption.isEmpty
                                                    ? 'Soulm8 Moment'
                                                    : caption,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color:
                                                      Soulm8Theme.inkPrimary,
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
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
