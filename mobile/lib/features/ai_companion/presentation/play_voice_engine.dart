import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

enum BodyViewSide { both, front, back }

class BodyTouchZone {
  final String id;
  final String zoneKey;
  final String label;
  final bool isBackView;
  final double x;
  final double y;
  final String soundAsset;

  const BodyTouchZone({
    required this.id,
    required this.zoneKey,
    required this.label,
    required this.isBackView,
    required this.x,
    required this.y,
    required this.soundAsset,
  });
}

class PlayReactionResult {
  final BodyTouchZone zone;
  final String reactionText;
  final String emoji;

  const PlayReactionResult({
    required this.zone,
    required this.reactionText,
    required this.emoji,
  });
}

class PlayVoiceEngine {
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _sfxPlayer = AudioPlayer();
  final Random _random = Random();

  final ValueNotifier<bool> isPlaying = ValueNotifier<bool>(false);

  bool _initialized = false;
  bool _soundEnabled = true;
  double _volume = 0.85;
  String _voiceGender = 'female';
  Timer? _waveFallbackTimer;

  List<Map<String, String>> _femaleVoices = [];
  List<Map<String, String>> _maleVoices = [];

  final Map<String, int> _lastIndexByZone = {};

  static const Map<String, List<Map<String, String>>> _femaleReactions = {
    'shoulders': [
      {
        'emoji': '😌',
        'caption': 'Mmm... gentle shoulder rub feels amazing!',
        'speech': 'Mmm, gentle shoulder rub feels amazing!',
      },
      {
        'emoji': '🥰',
        'caption': 'Ooh! Right on my shoulder... so relaxing~',
        'speech': 'Ooh! Right on my shoulder, so relaxing!',
      },
      {
        'emoji': '✨',
        'caption': 'Hehe, soft touch there melts the tension!',
        'speech': 'Hehe, soft touch there melts the tension!',
      },
    ],
    'arms': [
      {
        'emoji': '🤭',
        'caption': 'Hehe! Easy on my arm, I get ticklish!',
        'speech': 'Hehe! Easy on my arm, I get ticklish!',
      },
      {
        'emoji': '💖',
        'caption': 'Ooh, warm hands... that made me smile!',
        'speech': 'Ooh, warm hands, that made me smile!',
      },
      {
        'emoji': '😊',
        'caption': 'Haha, tapping my arm to get my attention?',
        'speech': 'Haha, tapping my arm to get my attention?',
      },
    ],
    'hands': [
      {
        'emoji': '💕',
        'caption': 'Aww! Holding hands already? So sweet!',
        'speech': 'Aww! Holding hands already? That is so sweet!',
      },
      {
        'emoji': '😍',
        'caption': 'Hehe, gentle hand squeeze feels cozy!',
        'speech': 'Hehe, gentle hand squeeze feels so cozy!',
      },
      {
        'emoji': '🙌',
        'caption': 'Ooh, surprise high-five or hold hands?',
        'speech': 'Ooh, surprise high five, or are we holding hands?',
      },
    ],
    'upper_back': [
      {
        'emoji': '😍',
        'caption': 'Ohh... upper back rubs feel so good!',
        'speech': 'Ohh, that feels so good! Right between my shoulders!',
      },
      {
        'emoji': '💆',
        'caption': 'Mmm... so soothing on my upper back~',
        'speech': 'Mmm, so soothing right there on my upper back!',
      },
      {
        'emoji': '💖',
        'caption': 'Hehe, best massage spot ever right there!',
        'speech': 'Hehe, best massage spot ever right there!',
      },
    ],
    'waist': [
      {
        'emoji': '😆',
        'caption': 'Haha! Hey! My waist is super ticklish!',
        'speech': 'Haha! Hey! My waist is super ticklish!',
      },
      {
        'emoji': '🙈',
        'caption': 'Eep! You found my secret tickle spot!',
        'speech': 'Eep! Haha stop, you found my secret tickle spot!',
      },
      {
        'emoji': '🤭',
        'caption': 'Hehe! Careful around my waist, I jump!',
        'speech': 'Hehe! Careful around my waist, I jump right there!',
      },
    ],
    'thighs': [
      {
        'emoji': '😉',
        'caption': 'Ooh! Surprise tap—feeling playful today?',
        'speech': 'Ooh! Surprise tap! Feeling playfully bold today?',
      },
      {
        'emoji': '😊',
        'caption': 'Hehe, careful! Quick reflexes right there!',
        'speech': 'Hehe, careful! Quick reflexes right there!',
      },
      {
        'emoji': '✨',
        'caption': 'Haha, wait—that actually tickled a little!',
        'speech': 'Haha, wait, that actually tickled a little!',
      },
    ],
    'legs': [
      {
        'emoji': '😄',
        'caption': 'Hehe! Tapping my leg? So playful!',
        'speech': 'Hehe! Tapping my leg? You are so playful!',
      },
      {
        'emoji': '🌟',
        'caption': 'Ooh, light calf rub feels super comfy!',
        'speech': 'Ooh, a light calf rub feels super comfy!',
      },
      {
        'emoji': '😆',
        'caption': 'Haha, ticklish calves alert! Easy does it!',
        'speech': 'Haha, ticklish calves alert! Easy does it!',
      },
    ],
  };

  static const Map<String, List<Map<String, String>>> _maleReactions = {
    'shoulders': [
      {
        'emoji': '😄',
        'caption': 'Ooh! Solid shoulder rub—I totally needed that!',
        'speech': 'Ooh! Solid shoulder rub, I totally needed that!',
      },
      {
        'emoji': '😌',
        'caption': 'Haha, right on the shoulder! Feels great!',
        'speech': 'Haha, right on the shoulder! Feels pretty great!',
      },
      {
        'emoji': '✨',
        'caption': 'Whoa, gentle squeeze there—super relaxing!',
        'speech': 'Whoa, gentle squeeze right there, super relaxing!',
      },
    ],
    'arms': [
      {
        'emoji': '😉',
        'caption': 'Haha! Checking out the arm strength?',
        'speech': 'Haha! Checking out the arm strength, huh?',
      },
      {
        'emoji': '😊',
        'caption': 'Hey, gentle tap on the arm—I like the vibe!',
        'speech': 'Hey, gentle tap on the arm, I like your playful mood!',
      },
      {
        'emoji': '💪',
        'caption': 'Ooh, warm touch on my arm! Feeling energized!',
        'speech': 'Ooh, nice warm touch on my arm!',
      },
    ],
    'hands': [
      {
        'emoji': '🙌',
        'caption': 'Hey! Smooth move reaching for my hand!',
        'speech': 'Hey there! Smooth move reaching for my hand!',
      },
      {
        'emoji': '💛',
        'caption': 'Aww, warm hand squeeze—great vibes!',
        'speech': 'Aww, warm hand squeeze, always good vibes with you!',
      },
      {
        'emoji': '😁',
        'caption': 'Haha! High five or cozy hold? Your call!',
        'speech': 'Haha! High five or holding hands? Your call!',
      },
    ],
    'upper_back': [
      {
        'emoji': '😌',
        'caption': 'Mmm... upper back relief feels unbelievable!',
        'speech': 'Mmm, right on the upper back, that feels unbelievable!',
      },
      {
        'emoji': '💆',
        'caption': 'Ooh! Best back rub spot right between shoulders!',
        'speech': 'Ooh! Best back rub spot right between my shoulders!',
      },
      {
        'emoji': '😄',
        'caption': 'Haah... melts the whole day’s stress away!',
        'speech': 'Haah, that melts the whole day right away!',
      },
    ],
    'waist': [
      {
        'emoji': '😂',
        'caption': 'Whoa! Hahaha, you found my ticklish waist!',
        'speech': 'Whoa! Hahaha, you found my ticklish waist spot!',
      },
      {
        'emoji': '😆',
        'caption': 'Hey! Careful on the waist, I jump there!',
        'speech': 'Hey! Careful around the ribs, I totally jump there!',
      },
      {
        'emoji': '😜',
        'caption': 'Haha! Sneaky waist tickle—I tickle back!',
        'speech': 'Haha! Sneaky waist tickle, watch out I tickle back!',
      },
    ],
    'thighs': [
      {
        'emoji': '😏',
        'caption': 'Whoa! Leg day definitely paid off, right?',
        'speech': 'Whoa! Leg day definitely paid off, right?',
      },
      {
        'emoji': '😄',
        'caption': 'Haha! Surprise tap on the thigh—got me smiling!',
        'speech': 'Haha! Surprise tap on the thigh, you caught me off guard!',
      },
      {
        'emoji': '✨',
        'caption': 'Hey! Quick surprise tap—feeling playful!',
        'speech': 'Hey! Quick surprise tap, I see you feeling playful!',
      },
    ],
    'legs': [
      {
        'emoji': '😁',
        'caption': 'Haha, tapping the calves? Ready for a run!',
        'speech': 'Haha, checking the calves? Ready for a run!',
      },
      {
        'emoji': '🌟',
        'caption': 'Ooh, light calf stretch feels super nice!',
        'speech': 'Ooh, light calf rub feels super relaxing!',
      },
      {
        'emoji': '😄',
        'caption': 'Whoa! Quick leg poke got me laughing!',
        'speech': 'Whoa! Quick leg tap got me laughing!',
      },
    ],
  };

  Future<void> init({String voiceGender = 'female'}) async {
    _voiceGender = voiceGender == 'male' ? 'male' : 'female';
    if (_initialized) return;
    _initialized = true;

    try {
      await _tts.setLanguage('en-US');
      await _tts.awaitSpeakCompletion(false);

      _tts.setStartHandler(() {
        isPlaying.value = true;
      });
      _tts.setCompletionHandler(() {
        _waveFallbackTimer?.cancel();
        isPlaying.value = false;
      });
      _tts.setCancelHandler(() {
        _waveFallbackTimer?.cancel();
        isPlaying.value = false;
      });
      _tts.setErrorHandler((_) {
        _waveFallbackTimer?.cancel();
        isPlaying.value = false;
      });

      final rawVoices = await _tts.getVoices;
      if (rawVoices is List) {
        for (final v in rawVoices) {
          if (v is Map) {
            final name = v['name']?.toString() ?? '';
            final locale = v['locale']?.toString() ?? '';
            if (name.isEmpty || !locale.toLowerCase().startsWith('en')) {
              continue;
            }
            final lower = name.toLowerCase();
            final entry = {'name': name, 'locale': locale};
            if (lower.contains('female') ||
                lower.contains('sfg') ||
                lower.contains('tpf') ||
                lower.contains('iob') ||
                lower.contains('samantha') ||
                lower.contains('karen') ||
                lower.contains('victoria')) {
              _femaleVoices.add(entry);
            } else if (lower.contains('male') ||
                lower.contains('iom') ||
                lower.contains('iol') ||
                lower.contains('tpm') ||
                lower.contains('daniel') ||
                lower.contains('alex')) {
              _maleVoices.add(entry);
            }
          }
        }
      }

      await _applyVoiceSettings();
      await _sfxPlayer.setVolume(_soundEnabled ? _volume : 0.0);
    } catch (_) {
      // Safe fallback when plugin channels are unavailable (e.g. unit tests)
    }
  }

  Future<void> _applyVoiceSettings() async {
    try {
      final isMale = _voiceGender == 'male';
      await _tts.setVolume(_soundEnabled ? _volume : 0.0);
      await _tts.setPitch(isMale ? 0.80 : 1.24);
      await _tts.setSpeechRate(isMale ? 0.47 : 0.51);

      final pool = isMale ? _maleVoices : _femaleVoices;
      if (pool.isNotEmpty) {
        await _tts.setVoice(pool.first);
      }
    } catch (_) {}
  }

  Future<void> setVoiceGender(String gender) async {
    _voiceGender = gender == 'male' ? 'male' : 'female';
    await _applyVoiceSettings();
  }

  Future<void> setSoundEnabled(bool enabled) async {
    _soundEnabled = enabled;
    try {
      await _tts.setVolume(_soundEnabled ? _volume : 0.0);
      await _sfxPlayer.setVolume(_soundEnabled ? _volume : 0.0);
      if (!_soundEnabled) {
        await stopAll();
      }
    } catch (_) {}
  }

  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    try {
      await _tts.setVolume(_soundEnabled ? _volume : 0.0);
      await _sfxPlayer.setVolume(_soundEnabled ? _volume : 0.0);
    } catch (_) {}
  }

  Future<PlayReactionResult> triggerZone(BodyTouchZone zone) async {
    final table = _voiceGender == 'male' ? _maleReactions : _femaleReactions;
    final list = table[zone.zoneKey] ?? _femaleReactions['shoulders']!;

    int index = _random.nextInt(list.length);
    if (list.length > 1 && _lastIndexByZone[zone.zoneKey] == index) {
      index = (index + 1) % list.length;
    }
    _lastIndexByZone[zone.zoneKey] = index;

    final chosen = list[index];
    final result = PlayReactionResult(
      zone: zone,
      reactionText: chosen['caption']!,
      emoji: chosen['emoji']!,
    );

    _waveFallbackTimer?.cancel();
    isPlaying.value = _soundEnabled;
    if (_soundEnabled) {
      _waveFallbackTimer = Timer(const Duration(milliseconds: 2200), () {
        isPlaying.value = false;
      });
    }

    if (_soundEnabled) {
      try {
        await _tts.stop();
        await _sfxPlayer.stop();
        await _sfxPlayer.setVolume(_volume);
        await _sfxPlayer.play(AssetSource(zone.soundAsset));
      } catch (_) {}

      try {
        await _applyVoiceSettings();
        await _tts.speak(chosen['speech']!);
      } catch (_) {}
    }

    return result;
  }

  Future<void> playPreviewVoice() async {
    if (!_soundEnabled) return;
    _waveFallbackTimer?.cancel();
    isPlaying.value = true;
    _waveFallbackTimer = Timer(const Duration(milliseconds: 1800), () {
      isPlaying.value = false;
    });
    try {
      await _tts.stop();
      await _sfxPlayer.stop();
      await _sfxPlayer.setVolume(_volume);
      await _sfxPlayer.play(AssetSource('sounds/sparkle_ting.wav'));
      await _applyVoiceSettings();
      await _tts.speak(
        _voiceGender == 'male'
            ? 'Hey! Male voice mode is active now!'
            : 'Hehe! Female voice mode is active now!',
      );
    } catch (_) {}
  }

  Future<void> stopAll() async {
    _waveFallbackTimer?.cancel();
    isPlaying.value = false;
    try {
      await _tts.stop();
      await _sfxPlayer.stop();
    } catch (_) {}
  }

  void dispose() {
    _waveFallbackTimer?.cancel();
    unawaited(stopAll());
    unawaited(_sfxPlayer.dispose());
    isPlaying.dispose();
  }
}
