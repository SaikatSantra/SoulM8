import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'play_voice_engine.dart';

class TouchAndPlayDialog extends StatefulWidget {
  final String initialGender;
  final String? companionName;

  const TouchAndPlayDialog({
    super.key,
    this.initialGender = 'female',
    this.companionName,
  });

  static Future<void> show(
    BuildContext context, {
    String initialGender = 'female',
    String? companionName,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: const Color(0xFF281038).withValues(alpha: 0.56),
      builder: (_) => TouchAndPlayDialog(
        initialGender: initialGender,
        companionName: companionName,
      ),
    );
  }

  @override
  State<TouchAndPlayDialog> createState() => _TouchAndPlayDialogState();
}

class _TouchAndPlayDialogState extends State<TouchAndPlayDialog>
    with TickerProviderStateMixin {
  final PlayVoiceEngine _voiceEngine = PlayVoiceEngine();

  late String _bodyGender; // 'female' | 'male'
  late String _voiceGender; // 'female' | 'male'
  BodyViewSide _viewSide = BodyViewSide.both;

  bool _soundEnabled = true;
  double _volume = 0.85;
  bool _isPlayingWave = false;
  bool _spotlightWaveAll = false;

  String? _selectedZoneId;
  String _reactionEmoji = '💜';
  String _reactionText = 'Tap any glowing point to play!';
  bool _showFloatingBubble = false;
  Timer? _floatingBubbleTimer;
  Timer? _spotlightTimer;

  late AnimationController _pulseController;
  late AnimationController _rippleController;
  late AnimationController _waveController;

  static const List<BodyTouchZone> _femaleZones = [
    // Front (aligned to transparent uploaded body_female_front.png)
    BodyTouchZone(
      id: 'f_l_shoulder',
      zoneKey: 'shoulders',
      label: 'Left Shoulder',
      isBackView: false,
      x: 0.36,
      y: 0.215,
      soundAsset: 'sounds/sparkle_ting.wav',
    ),
    BodyTouchZone(
      id: 'f_r_shoulder',
      zoneKey: 'shoulders',
      label: 'Right Shoulder',
      isBackView: false,
      x: 0.69,
      y: 0.210,
      soundAsset: 'sounds/sparkle_ting.wav',
    ),
    BodyTouchZone(
      id: 'f_l_arm',
      zoneKey: 'arms',
      label: 'Left Arm',
      isBackView: false,
      x: 0.25,
      y: 0.415,
      soundAsset: 'sounds/soft_chime.wav',
    ),
    BodyTouchZone(
      id: 'f_r_arm',
      zoneKey: 'arms',
      label: 'Right Arm',
      isBackView: false,
      x: 0.75,
      y: 0.415,
      soundAsset: 'sounds/soft_chime.wav',
    ),
    BodyTouchZone(
      id: 'f_l_waist',
      zoneKey: 'waist',
      label: 'Waist Side',
      isBackView: false,
      x: 0.41,
      y: 0.375,
      soundAsset: 'sounds/bubble_pop.wav',
    ),
    BodyTouchZone(
      id: 'f_r_waist',
      zoneKey: 'waist',
      label: 'Waist Side',
      isBackView: false,
      x: 0.62,
      y: 0.375,
      soundAsset: 'sounds/bubble_pop.wav',
    ),
    BodyTouchZone(
      id: 'f_l_hand',
      zoneKey: 'hands',
      label: 'Left Hand',
      isBackView: false,
      x: 0.19,
      y: 0.545,
      soundAsset: 'sounds/soft_chime.wav',
    ),
    BodyTouchZone(
      id: 'f_r_hand',
      zoneKey: 'hands',
      label: 'Right Hand',
      isBackView: false,
      x: 0.79,
      y: 0.535,
      soundAsset: 'sounds/soft_chime.wav',
    ),
    BodyTouchZone(
      id: 'f_l_thigh',
      zoneKey: 'thighs',
      label: 'Left Thigh',
      isBackView: false,
      x: 0.40,
      y: 0.560,
      soundAsset: 'sounds/airy_bell.wav',
    ),
    BodyTouchZone(
      id: 'f_r_thigh',
      zoneKey: 'thighs',
      label: 'Right Thigh',
      isBackView: false,
      x: 0.58,
      y: 0.585,
      soundAsset: 'sounds/airy_bell.wav',
    ),
    BodyTouchZone(
      id: 'f_l_leg',
      zoneKey: 'legs',
      label: 'Left Leg',
      isBackView: false,
      x: 0.43,
      y: 0.770,
      soundAsset: 'sounds/airy_bell.wav',
    ),
    BodyTouchZone(
      id: 'f_r_leg',
      zoneKey: 'legs',
      label: 'Right Leg',
      isBackView: false,
      x: 0.57,
      y: 0.770,
      soundAsset: 'sounds/airy_bell.wav',
    ),

    // Back (aligned to transparent uploaded body_female_back.png)
    BodyTouchZone(
      id: 'f_b_l_shoulder',
      zoneKey: 'shoulders',
      label: 'Left Shoulder',
      isBackView: true,
      x: 0.34,
      y: 0.215,
      soundAsset: 'sounds/sparkle_ting.wav',
    ),
    BodyTouchZone(
      id: 'f_b_r_shoulder',
      zoneKey: 'shoulders',
      label: 'Right Shoulder',
      isBackView: true,
      x: 0.67,
      y: 0.215,
      soundAsset: 'sounds/sparkle_ting.wav',
    ),
    BodyTouchZone(
      id: 'f_b_upper_back',
      zoneKey: 'upper_back',
      label: 'Upper Back',
      isBackView: true,
      x: 0.50,
      y: 0.275,
      soundAsset: 'sounds/heart_pulse.wav',
    ),
    BodyTouchZone(
      id: 'f_b_l_waist',
      zoneKey: 'waist',
      label: 'Waist Side',
      isBackView: true,
      x: 0.39,
      y: 0.375,
      soundAsset: 'sounds/bubble_pop.wav',
    ),
    BodyTouchZone(
      id: 'f_b_r_waist',
      zoneKey: 'waist',
      label: 'Waist Side',
      isBackView: true,
      x: 0.62,
      y: 0.375,
      soundAsset: 'sounds/bubble_pop.wav',
    ),
    BodyTouchZone(
      id: 'f_b_l_arm',
      zoneKey: 'arms',
      label: 'Left Arm',
      isBackView: true,
      x: 0.28,
      y: 0.420,
      soundAsset: 'sounds/soft_chime.wav',
    ),
    BodyTouchZone(
      id: 'f_b_r_arm',
      zoneKey: 'arms',
      label: 'Right Arm',
      isBackView: true,
      x: 0.73,
      y: 0.420,
      soundAsset: 'sounds/soft_chime.wav',
    ),
    BodyTouchZone(
      id: 'f_b_l_hand',
      zoneKey: 'hands',
      label: 'Left Hand',
      isBackView: true,
      x: 0.24,
      y: 0.535,
      soundAsset: 'sounds/soft_chime.wav',
    ),
    BodyTouchZone(
      id: 'f_b_r_hand',
      zoneKey: 'hands',
      label: 'Right Hand',
      isBackView: true,
      x: 0.77,
      y: 0.535,
      soundAsset: 'sounds/soft_chime.wav',
    ),
    BodyTouchZone(
      id: 'f_b_l_thigh',
      zoneKey: 'thighs',
      label: 'Left Thigh',
      isBackView: true,
      x: 0.40,
      y: 0.605,
      soundAsset: 'sounds/airy_bell.wav',
    ),
    BodyTouchZone(
      id: 'f_b_r_thigh',
      zoneKey: 'thighs',
      label: 'Right Thigh',
      isBackView: true,
      x: 0.60,
      y: 0.605,
      soundAsset: 'sounds/airy_bell.wav',
    ),
    BodyTouchZone(
      id: 'f_b_l_leg',
      zoneKey: 'legs',
      label: 'Left Calf',
      isBackView: true,
      x: 0.44,
      y: 0.775,
      soundAsset: 'sounds/airy_bell.wav',
    ),
    BodyTouchZone(
      id: 'f_b_r_leg',
      zoneKey: 'legs',
      label: 'Right Calf',
      isBackView: true,
      x: 0.57,
      y: 0.775,
      soundAsset: 'sounds/airy_bell.wav',
    ),
  ];

  static const List<BodyTouchZone> _maleZones = [
    // Front (aligned to transparent uploaded body_male_front.png)
    BodyTouchZone(
      id: 'm_l_shoulder',
      zoneKey: 'shoulders',
      label: 'Left Shoulder',
      isBackView: false,
      x: 0.31,
      y: 0.220,
      soundAsset: 'sounds/sparkle_ting.wav',
    ),
    BodyTouchZone(
      id: 'm_r_shoulder',
      zoneKey: 'shoulders',
      label: 'Right Shoulder',
      isBackView: false,
      x: 0.69,
      y: 0.220,
      soundAsset: 'sounds/sparkle_ting.wav',
    ),
    BodyTouchZone(
      id: 'm_l_arm',
      zoneKey: 'arms',
      label: 'Left Arm',
      isBackView: false,
      x: 0.24,
      y: 0.405,
      soundAsset: 'sounds/soft_chime.wav',
    ),
    BodyTouchZone(
      id: 'm_r_arm',
      zoneKey: 'arms',
      label: 'Right Arm',
      isBackView: false,
      x: 0.75,
      y: 0.405,
      soundAsset: 'sounds/soft_chime.wav',
    ),
    BodyTouchZone(
      id: 'm_l_waist',
      zoneKey: 'waist',
      label: 'Waist Side',
      isBackView: false,
      x: 0.38,
      y: 0.370,
      soundAsset: 'sounds/bubble_pop.wav',
    ),
    BodyTouchZone(
      id: 'm_r_waist',
      zoneKey: 'waist',
      label: 'Waist Side',
      isBackView: false,
      x: 0.62,
      y: 0.370,
      soundAsset: 'sounds/bubble_pop.wav',
    ),
    BodyTouchZone(
      id: 'm_l_hand',
      zoneKey: 'hands',
      label: 'Left Hand',
      isBackView: false,
      x: 0.22,
      y: 0.530,
      soundAsset: 'sounds/soft_chime.wav',
    ),
    BodyTouchZone(
      id: 'm_r_hand',
      zoneKey: 'hands',
      label: 'Right Hand',
      isBackView: false,
      x: 0.76,
      y: 0.530,
      soundAsset: 'sounds/soft_chime.wav',
    ),
    BodyTouchZone(
      id: 'm_l_thigh',
      zoneKey: 'thighs',
      label: 'Left Thigh',
      isBackView: false,
      x: 0.40,
      y: 0.585,
      soundAsset: 'sounds/airy_bell.wav',
    ),
    BodyTouchZone(
      id: 'm_r_thigh',
      zoneKey: 'thighs',
      label: 'Right Thigh',
      isBackView: false,
      x: 0.60,
      y: 0.585,
      soundAsset: 'sounds/airy_bell.wav',
    ),
    BodyTouchZone(
      id: 'm_l_leg',
      zoneKey: 'legs',
      label: 'Left Leg',
      isBackView: false,
      x: 0.41,
      y: 0.770,
      soundAsset: 'sounds/airy_bell.wav',
    ),
    BodyTouchZone(
      id: 'm_r_leg',
      zoneKey: 'legs',
      label: 'Right Leg',
      isBackView: false,
      x: 0.59,
      y: 0.770,
      soundAsset: 'sounds/airy_bell.wav',
    ),

    // Back (aligned to transparent uploaded body_male_back.png)
    BodyTouchZone(
      id: 'm_b_l_shoulder',
      zoneKey: 'shoulders',
      label: 'Left Shoulder',
      isBackView: true,
      x: 0.31,
      y: 0.215,
      soundAsset: 'sounds/sparkle_ting.wav',
    ),
    BodyTouchZone(
      id: 'm_b_r_shoulder',
      zoneKey: 'shoulders',
      label: 'Right Shoulder',
      isBackView: true,
      x: 0.69,
      y: 0.215,
      soundAsset: 'sounds/sparkle_ting.wav',
    ),
    BodyTouchZone(
      id: 'm_b_upper_back',
      zoneKey: 'upper_back',
      label: 'Upper Back',
      isBackView: true,
      x: 0.50,
      y: 0.275,
      soundAsset: 'sounds/heart_pulse.wav',
    ),
    BodyTouchZone(
      id: 'm_b_l_waist',
      zoneKey: 'waist',
      label: 'Waist Side',
      isBackView: true,
      x: 0.38,
      y: 0.375,
      soundAsset: 'sounds/bubble_pop.wav',
    ),
    BodyTouchZone(
      id: 'm_b_r_waist',
      zoneKey: 'waist',
      label: 'Waist Side',
      isBackView: true,
      x: 0.62,
      y: 0.375,
      soundAsset: 'sounds/bubble_pop.wav',
    ),
    BodyTouchZone(
      id: 'm_b_l_arm',
      zoneKey: 'arms',
      label: 'Left Arm',
      isBackView: true,
      x: 0.24,
      y: 0.405,
      soundAsset: 'sounds/soft_chime.wav',
    ),
    BodyTouchZone(
      id: 'm_b_r_arm',
      zoneKey: 'arms',
      label: 'Right Arm',
      isBackView: true,
      x: 0.75,
      y: 0.405,
      soundAsset: 'sounds/soft_chime.wav',
    ),
    BodyTouchZone(
      id: 'm_b_l_hand',
      zoneKey: 'hands',
      label: 'Left Hand',
      isBackView: true,
      x: 0.23,
      y: 0.530,
      soundAsset: 'sounds/soft_chime.wav',
    ),
    BodyTouchZone(
      id: 'm_b_r_hand',
      zoneKey: 'hands',
      label: 'Right Hand',
      isBackView: true,
      x: 0.77,
      y: 0.530,
      soundAsset: 'sounds/soft_chime.wav',
    ),
    BodyTouchZone(
      id: 'm_b_l_thigh',
      zoneKey: 'thighs',
      label: 'Left Thigh',
      isBackView: true,
      x: 0.40,
      y: 0.595,
      soundAsset: 'sounds/airy_bell.wav',
    ),
    BodyTouchZone(
      id: 'm_b_r_thigh',
      zoneKey: 'thighs',
      label: 'Right Thigh',
      isBackView: true,
      x: 0.60,
      y: 0.595,
      soundAsset: 'sounds/airy_bell.wav',
    ),
    BodyTouchZone(
      id: 'm_b_l_leg',
      zoneKey: 'legs',
      label: 'Left Calf',
      isBackView: true,
      x: 0.41,
      y: 0.775,
      soundAsset: 'sounds/airy_bell.wav',
    ),
    BodyTouchZone(
      id: 'm_b_r_leg',
      zoneKey: 'legs',
      label: 'Right Calf',
      isBackView: true,
      x: 0.59,
      y: 0.775,
      soundAsset: 'sounds/airy_bell.wav',
    ),
  ];

  @override
  void initState() {
    super.initState();
    final g = widget.initialGender.toLowerCase() == 'male' ? 'male' : 'female';
    _bodyGender = g;
    _voiceGender = g;

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _voiceEngine.isPlaying.addListener(_onPlayingChanged);
    unawaited(_voiceEngine.init(voiceGender: _voiceGender));
  }

  void _onPlayingChanged() {
    if (!mounted) return;
    final active = _voiceEngine.isPlaying.value;
    setState(() => _isPlayingWave = active);
    if (active) {
      if (!_waveController.isAnimating) {
        _waveController.repeat(reverse: true);
      }
    } else {
      _waveController.stop();
      _waveController.value = 0.0;
    }
  }

  @override
  void dispose() {
    _floatingBubbleTimer?.cancel();
    _spotlightTimer?.cancel();
    _voiceEngine.isPlaying.removeListener(_onPlayingChanged);
    _voiceEngine.dispose();
    _pulseController.dispose();
    _rippleController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  Future<void> _handleZoneTap(BodyTouchZone zone) async {
    HapticFeedback.lightImpact();

    setState(() {
      _selectedZoneId = zone.id;
      _showFloatingBubble = true;
    });
    _rippleController.forward(from: 0.0);

    final result = await _voiceEngine.triggerZone(zone);
    if (!mounted) return;

    setState(() {
      _reactionEmoji = result.emoji;
      _reactionText = result.reactionText;
    });

    _floatingBubbleTimer?.cancel();
    _floatingBubbleTimer = Timer(const Duration(milliseconds: 2800), () {
      if (mounted) {
        setState(() => _showFloatingBubble = false);
      }
    });
  }

  void _switchBodyModel(String gender) {
    if (_bodyGender == gender) return;
    HapticFeedback.selectionClick();
    setState(() {
      _bodyGender = gender;
      _voiceGender = gender;
      _selectedZoneId = null;
      _showFloatingBubble = false;
      _reactionEmoji = '✨';
      _reactionText = gender == 'male'
          ? 'Switched to Male model & voice'
          : 'Switched to Female model & voice';
    });
    unawaited(_voiceEngine.setVoiceGender(gender));
  }

  void _toggleVoiceGenderOnly() {
    HapticFeedback.selectionClick();
    final next = _voiceGender == 'female' ? 'male' : 'female';
    setState(() {
      _voiceGender = next;
      _reactionEmoji = next == 'female' ? '👩' : '👨';
      _reactionText =
          next == 'female' ? 'Female voice active!' : 'Male voice active!';
    });
    unawaited(_voiceEngine.setVoiceGender(next));
    unawaited(_voiceEngine.playPreviewVoice());
  }

  void _triggerSparkleShowcase() {
    HapticFeedback.mediumImpact();
    setState(() {
      _spotlightWaveAll = true;
      _showFloatingBubble = true;
      _reactionEmoji = '⚡';
      _reactionText = 'Ooh... all-around playful sparkle!';
    });
    _rippleController.forward(from: 0.0);

    final zones = _bodyGender == 'male' ? _maleZones : _femaleZones;
    unawaited(_voiceEngine.triggerZone(zones.first));

    _spotlightTimer?.cancel();
    _spotlightTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _spotlightWaveAll = false);
    });
    _floatingBubbleTimer?.cancel();
    _floatingBubbleTimer = Timer(const Duration(milliseconds: 2400), () {
      if (mounted) setState(() => _showFloatingBubble = false);
    });
  }

  String _assetPath({required bool isBack}) {
    if (_bodyGender == 'male') {
      return isBack
          ? 'assets/images/body_male_back.png'
          : 'assets/images/body_male_front.png';
    }
    return isBack
        ? 'assets/images/body_female_back.png'
        : 'assets/images/body_female_front.png';
  }

  List<BodyTouchZone> _zonesFor({required bool isBack}) {
    final all = _bodyGender == 'male' ? _maleZones : _femaleZones;
    return all.where((z) => z.isBackView == isBack).toList();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final maxDialogHeight = math.min(screenSize.height * 0.90, 770.0);
    final companionTitle = widget.companionName?.trim().isNotEmpty == true
        ? '${widget.companionName} • Playful Mode'
        : 'Playful Mode';

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 430,
          maxHeight: maxDialogHeight,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Stack(
            children: [
              // Warm blurred pink, purple, orange, and cream backdrop gradient
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFDA5AB6),
                        Color(0xFF9F5CE6),
                        Color(0xFFE77B8B),
                        Color(0xFFF6A47B),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: -60,
                left: -50,
                child: _AmbientGlowBlob(
                  size: 240,
                  color: const Color(0xFFFF66C4).withValues(alpha: 0.65),
                ),
              ),
              Positioned(
                top: 120,
                right: -70,
                child: _AmbientGlowBlob(
                  size: 230,
                  color: const Color(0xFFFFB878).withValues(alpha: 0.50),
                ),
              ),
              Positioned(
                bottom: -50,
                left: 10,
                child: _AmbientGlowBlob(
                  size: 260,
                  color: const Color(0xFFFFF0DD).withValues(alpha: 0.48),
                ),
              ),

              // Frosted acrylic card overlay
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.28),
                        const Color(0xFFFFEEF8).withValues(alpha: 0.16),
                        const Color(0xFF3E1848).withValues(alpha: 0.22),
                      ],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.62),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Header bar
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 14, 4),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.24),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.favorite_rounded,
                                    color: Colors.white,
                                    size: 13,
                                  ),
                                  const SizedBox(width: 5),
                                  ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxWidth: 125),
                                    child: Text(
                                      companionTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () {
                                final next = !_soundEnabled;
                                setState(() => _soundEnabled = next);
                                unawaited(_voiceEngine.setSoundEnabled(next));
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _soundEnabled
                                        ? Icons.volume_up_rounded
                                        : Icons.volume_off_rounded,
                                    color: Colors.white,
                                    size: 17,
                                  ),
                                  const SizedBox(width: 6),
                                  AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 200),
                                    width: 40,
                                    height: 22,
                                    padding: const EdgeInsets.all(2.5),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(999),
                                      gradient: _soundEnabled
                                          ? const LinearGradient(
                                              colors: [
                                                Color(0xFFF43F9E),
                                                Color(0xFFC026D3),
                                              ],
                                            )
                                          : null,
                                      color: _soundEnabled
                                          ? null
                                          : Colors.white.withValues(alpha: 0.30),
                                      border: Border.all(
                                        color:
                                            Colors.white.withValues(alpha: 0.6),
                                      ),
                                    ),
                                    child: AnimatedAlign(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      alignment: _soundEnabled
                                          ? Alignment.centerRight
                                          : Alignment.centerLeft,
                                      child: Container(
                                        width: 15,
                                        height: 15,
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => Navigator.of(context).pop(),
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.24),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.45),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  color: Colors.white,
                                  size: 17,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Title + Subtitle
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18),
                        child: Column(
                          children: [
                            Text(
                              'Touch & Play',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                shadows: [
                                  Shadow(
                                    color: Color(0x38280E38),
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Tap on any part and hear the reaction... 😉',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFFFDF2FB),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Female / Male Segmented Toggle
                      _buildGenderToggle(),

                      const SizedBox(height: 8),

                      // Interactive Full-Body Stage (Front & Back)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 280),
                                child: KeyedSubtree(
                                  key: ValueKey('$_bodyGender-${_viewSide.name}'),
                                  child: _buildBodyStage(),
                                ),
                              ),

                              // Floating reaction bubble matching video
                              Positioned(
                                bottom: 10,
                                left: 22,
                                right: 22,
                                child: IgnorePointer(
                                  child: AnimatedOpacity(
                                    duration:
                                        const Duration(milliseconds: 250),
                                    opacity: _showFloatingBubble ? 1.0 : 0.0,
                                    child: Center(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 7),
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.88),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 1.2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFEC4899)
                                                  .withValues(alpha: 0.30),
                                              blurRadius: 16,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          '$_reactionEmoji $_reactionText',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0xFF281234),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Front / Back View Toggle
                      _buildViewSideToggle(),

                      const SizedBox(height: 8),

                      // Waveform + Reaction Caption + Volume Control Bar
                      _buildAudioControlBar(),

                      const SizedBox(height: 8),

                      // Bottom 4 Interactive Feature Badges
                      _buildBottomFeatureRow(),

                      const SizedBox(height: 12),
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

  Widget _buildGenderToggle() {
    return Container(
      padding: const EdgeInsets.all(3.5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _pillSegment(
            label: '♀ Female',
            selected: _bodyGender == 'female',
            onTap: () => _switchBodyModel('female'),
          ),
          _pillSegment(
            label: '♂ Male',
            selected: _bodyGender == 'male',
            onTap: () => _switchBodyModel('male'),
          ),
        ],
      ),
    );
  }

  Widget _buildViewSideToggle() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.42)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _pillSegment(
            label: '👤 Front',
            selected: _viewSide == BodyViewSide.front ||
                _viewSide == BodyViewSide.both,
            onTap: () => setState(() {
              _viewSide = _viewSide == BodyViewSide.front
                  ? BodyViewSide.both
                  : BodyViewSide.front;
            }),
            compact: true,
          ),
          _pillSegment(
            label: '👤 Back',
            selected: _viewSide == BodyViewSide.back,
            onTap: () => setState(() {
              _viewSide = _viewSide == BodyViewSide.back
                  ? BodyViewSide.both
                  : BodyViewSide.back;
            }),
            compact: true,
          ),
        ],
      ),
    );
  }

  Widget _pillSegment({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    bool compact = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 16 : 18,
          vertical: compact ? 6 : 7,
        ),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  colors: [Color(0xFFF43F9E), Color(0xFFBE29CF)],
                )
              : null,
          borderRadius: BorderRadius.circular(999),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: const Color(0xFFF43F9E).withValues(alpha: 0.40),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: compact ? 12 : 13,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildBodyStage() {
    if (_viewSide == BodyViewSide.front) {
      return Center(
        child: _buildSingleFigurePanel(isBack: false),
      );
    }
    if (_viewSide == BodyViewSide.back) {
      return Center(
        child: _buildSingleFigurePanel(isBack: true),
      );
    }
    return Row(
      children: [
        Expanded(child: _buildSingleFigurePanel(isBack: false)),
        const SizedBox(width: 8),
        Expanded(child: _buildSingleFigurePanel(isBack: true)),
      ],
    );
  }

  Widget _buildSingleFigurePanel({required bool isBack}) {
    final zones = _zonesFor(isBack: isBack);

    return Center(
      child: AspectRatio(
        aspectRatio: 496 / 1024,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;

              final asset = _assetPath(isBack: isBack);
              final isTransparent = asset.endsWith('.png');

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: isTransparent
                        ? Image.asset(
                            asset,
                            fit: BoxFit.contain,
                          )
                        : ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.white,
                                Colors.white,
                                Colors.transparent,
                              ],
                              stops: [0.0, 0.05, 0.94, 1.0],
                            ).createShader(bounds),
                            blendMode: BlendMode.dstIn,
                            child: Image.asset(
                              asset,
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),

                    // Top subtle view tag
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.24),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          isBack ? 'BACK' : 'FRONT',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),

                    // Interactive glowing touch zones
                    ...zones.map((zone) {
                      final isSelected = _selectedZoneId == zone.id;
                      final dotBox = (w * 0.16).clamp(16.0, 38.0);

                      return Positioned(
                        left: (zone.x * w) - (dotBox / 2),
                        top: (zone.y * h) - (dotBox / 2),
                        width: dotBox,
                        height: dotBox,
                        child: Semantics(
                          button: true,
                          label: zone.label,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _handleZoneTap(zone),
                            child: AnimatedBuilder(
                              animation: Listenable.merge(
                                [_pulseController, _rippleController],
                              ),
                              builder: (context, _) {
                                final pulse = _pulseController.value;
                                final ripple = (isSelected || _spotlightWaveAll)
                                    ? _rippleController.value
                                    : 0.0;

                                return CustomPaint(
                                  painter: _TouchSpotPainter(
                                    pulse: pulse,
                                    rippleProgress: ripple,
                                    isSelected: isSelected || _spotlightWaveAll,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
        ),
      );
  }

  Widget _buildAudioControlBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          // Animated Sound-Wave Visualizer
          SizedBox(
            width: 52,
            height: 26,
            child: AnimatedBuilder(
              animation: _waveController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _SoundWavePainter(
                    phase: _waveController.value,
                    isActive: _isPlayingWave && _soundEnabled,
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 8),

          // Active Reaction Pill
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
              ),
              child: Text(
                '$_reactionEmoji $_reactionText',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),

          // Compact Volume Control
          Icon(
            _volume <= 0.01 || !_soundEnabled
                ? Icons.volume_mute_rounded
                : Icons.volume_down_rounded,
            color: Colors.white,
            size: 16,
          ),
          SizedBox(
            width: 72,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 11),
                activeTrackColor: const Color(0xFFF43F9E),
                inactiveTrackColor: Colors.white.withValues(alpha: 0.35),
                thumbColor: Colors.white,
              ),
              child: Slider(
                value: _soundEnabled ? _volume : 0.0,
                onChanged: (val) {
                  setState(() {
                    _volume = val;
                    if (val > 0 && !_soundEnabled) {
                      _soundEnabled = true;
                      unawaited(_voiceEngine.setSoundEnabled(true));
                    }
                  });
                  unawaited(_voiceEngine.setVolume(val));
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomFeatureRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _featureBadge(
              icon: Icons.sentiment_satisfied_alt_rounded,
              label: 'Playful\nReactions',
              isHighlighted: false,
              onTap: () {
                final zones = _bodyGender == 'male' ? _maleZones : _femaleZones;
                final randomZone =
                    zones[DateTime.now().millisecond % zones.length];
                unawaited(_handleZoneTap(randomZone));
              },
            ),
          ),
          Expanded(
            child: _featureBadge(
              icon: Icons.graphic_eq_rounded,
              label: _voiceGender == 'female'
                  ? 'Voice:\n👩 Female'
                  : 'Voice:\n👨 Male',
              isHighlighted: true,
              onTap: _toggleVoiceGenderOnly,
            ),
          ),
          Expanded(
            child: _featureBadge(
              icon: Icons.star_rounded,
              label: 'Multiple\nSounds',
              isHighlighted: false,
              onTap: () {
                final zones = _bodyGender == 'male' ? _maleZones : _femaleZones;
                final waistOrBack = zones.firstWhere(
                  (z) => z.zoneKey == 'waist' || z.zoneKey == 'upper_back',
                  orElse: () => zones.first,
                );
                unawaited(_handleZoneTap(waistOrBack));
              },
            ),
          ),
          Expanded(
            child: _featureBadge(
              icon: Icons.bolt_rounded,
              label: 'Interactive\nFun',
              isHighlighted: _spotlightWaveAll,
              onTap: _triggerSparkleShowcase,
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureBadge({
    required IconData icon,
    required String label,
    required bool isHighlighted,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isHighlighted
                    ? const Color(0xFFF43F9E).withValues(alpha: 0.45)
                    : Colors.white.withValues(alpha: 0.18),
                border: Border.all(
                  color: isHighlighted
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.45),
                  width: isHighlighted ? 1.5 : 1.0,
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 17),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9.5,
                  height: 1.15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmbientGlowBlob extends StatelessWidget {
  final double size;
  final Color color;

  const _AmbientGlowBlob({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0.0)],
        ),
      ),
    );
  }
}

class _TouchSpotPainter extends CustomPainter {
  final double pulse;
  final double rippleProgress;
  final bool isSelected;

  const _TouchSpotPainter({
    required this.pulse,
    required this.rippleProgress,
    required this.isSelected,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Expanding glow ripple animation on touch
    if (isSelected && rippleProgress > 0.0 && rippleProgress < 1.0) {
      for (int ring = 0; ring < 2; ring++) {
        final t = (rippleProgress - ring * 0.22).clamp(0.0, 1.0);
        if (t <= 0) continue;
        final radius = (size.width * 0.22) + (t * size.width * 0.95);
        final alpha = (1.0 - t) * (ring == 0 ? 0.78 : 0.48);
        final ringPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0 - t
          ..color = (ring == 0
                  ? const Color(0xFFFFB6E6)
                  : const Color(0xFFFDE68A))
              .withValues(alpha: alpha);
        canvas.drawCircle(center, radius, ringPaint);
      }
    }

    // Soft outer glowing halo
    final outerRadius = (size.width * 0.30) + (pulse * 2.5);
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          (isSelected ? const Color(0xFFF43F9E) : Colors.white)
              .withValues(alpha: isSelected ? 0.68 : 0.48),
          (isSelected ? const Color(0xFFFDE047) : const Color(0xFFF9A8D4))
              .withValues(alpha: 0.16),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: outerRadius));
    canvas.drawCircle(center, outerRadius, auraPaint);

    // Subtle crisp border halo ring
    canvas.drawCircle(
      center,
      outerRadius * 0.72,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = Colors.white.withValues(alpha: isSelected ? 0.90 : 0.55),
    );

    // Bright center touch jewel
    canvas.drawCircle(
      center,
      isSelected ? 4.8 : 3.4,
      Paint()
        ..color = isSelected ? const Color(0xFFFFE4F4) : Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _TouchSpotPainter old) =>
      old.pulse != pulse ||
      old.rippleProgress != rippleProgress ||
      old.isSelected != isSelected;
}

class _SoundWavePainter extends CustomPainter {
  final double phase;
  final bool isActive;

  const _SoundWavePainter({
    required this.phase,
    required this.isActive,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const barCount = 13;
    final barWidth = 2.4;
    final gap = (size.width - barCount * barWidth) / (barCount - 1);
    final midY = size.height / 2;

    for (int i = 0; i < barCount; i++) {
      final norm = (i / (barCount - 1)) * math.pi;
      final wave = isActive
          ? 0.35 +
              0.65 *
                  ((0.5 + 0.5 * math.sin((phase * 2 * math.pi) + i * 0.85)) *
                      (0.45 + 0.55 * math.sin(norm)))
          : 0.18 + 0.22 * math.sin(norm);

      final barHeight = (size.height * wave).clamp(3.0, size.height);
      final x = i * (barWidth + gap);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, midY - barHeight / 2, barWidth, barHeight),
        const Radius.circular(99),
      );
      final paint = Paint()
        ..color = isActive
            ? const Color(0xFFFF70C8)
            : Colors.white.withValues(alpha: 0.65);
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SoundWavePainter old) =>
      old.phase != phase || old.isActive != isActive;
}
