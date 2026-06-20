import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  Completer<void>? _completer;

  Function(String word)? onWordSpoken;
  VoidCallback? onComplete;
  Function(String error)? onError;

  Future<void> init() async {
    if (_initialized) return;

    _tts.setStartHandler(() {
      debugPrint('TTS started');
    });

    _tts.setProgressHandler((text, startOffset, endOffset, word) {
      debugPrint('Word: $word');
      onWordSpoken?.call(word);
    });

    _tts.setCompletionHandler(() {
      debugPrint('TTS completed');
      _completer?.complete();
      onComplete?.call();
    });

    _tts.setCancelHandler(() {
      debugPrint('TTS cancelled');
      _completer?.complete();
    });

    _tts.setErrorHandler((error) {
      debugPrint('TTS error: $error');
      _completer?.completeError(error.toString());
      onError?.call(error.toString());
    });

    // false — allows progress callbacks to fire during speech
    await _tts.awaitSpeakCompletion(true);

    final defaultEngine = await _tts.getDefaultEngine;
    debugPrint('Default TTS engine: $defaultEngine');

    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.38);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.1);

    if (Platform.isAndroid) {
      await _tts.setQueueMode(0);
    }

    _initialized = true;
    debugPrint('TtsService: initialized successfully');
  }

  /// Speaks text and waits for completion via Completer.
  /// awaitSpeakCompletion(false) allows progress callbacks to fire.
  /// Completer bridges the gap — resolves when setCompletionHandler fires.
  Future<void> speak(String text) async {
    if (!_initialized) await init();
    await _tts.stop();

    _completer = Completer<void>();
    await _tts.speak(text);

    // Wait for completion handler to fire
    await _completer!.future;
    _completer = null;
  }

  Future<void> stop() async {
    _completer?.complete();
    _completer = null;
    await _tts.stop();
  }

  Future<void> dispose() async {
    _completer?.complete();
    _completer = null;
    await _tts.stop();
    _initialized = false;
  }
}
