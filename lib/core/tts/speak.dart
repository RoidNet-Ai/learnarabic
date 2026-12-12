import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';

/// On-device Arabic text-to-speech for lesson phrases. Uses the device's
/// installed Arabic voice; no audio files are bundled and nothing is sent
/// off the device.
class ArabicTts {
  ArabicTts._();

  static final FlutterTts _tts = FlutterTts();
  static bool _ready = false;
  static bool _available = false;

  static final bool _isTest =
      kIsWeb || Platform.environment.containsKey('FLUTTER_TEST');

  static Future<void> _init() async {
    if (_ready || _isTest) return;
    _ready = true;
    try {
      // Prefer a Saudi voice, then any installed Arabic voice. setLanguage
      // alone does not prove a voice exists, so availability is checked
      // explicitly; without one, speak() returns false and the UI tells the
      // user instead of staying silent.
      for (final lang in ['ar-SA', 'ar-EG', 'ar']) {
        final ok = await _tts.isLanguageAvailable(lang);
        if (ok == true) {
          await _tts.setLanguage(lang);
          _available = true;
          break;
        }
      }
      if (_available) await _tts.setSpeechRate(0.42);
    } catch (_) {
      _available = false;
    }
  }

  /// Speaks [text] in Arabic. Returns false when no Arabic voice is
  /// installed on the device so callers can tell the user.
  static Future<bool> speak(String text) async {
    await _init();
    if (!_available) return false;
    try {
      await _tts.stop();
      await _tts.speak(text);
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Small speaker button that reads an Arabic phrase out loud.
class SpeakPhraseButton extends StatelessWidget {
  const SpeakPhraseButton({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.volume_up_rounded),
      tooltip: context.tr('listen'),
      onPressed: () async {
        final ok = await ArabicTts.speak(text);
        if (!ok && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.tr('ttsUnavailable'))),
          );
        }
      },
    );
  }
}
