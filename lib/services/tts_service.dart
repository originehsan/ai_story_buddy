import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Wraps flutter_tts with reliable completion detection.
/// awaitSpeakCompletion called WITHOUT await — matches official example.
/// focus: true on Android activates onRangeStart() for word callbacks.
/// onComplete called manually after speak() — no callback dependency.
class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  Future<void>? _initFuture;

  Function(String word)? onWordSpoken;
  VoidCallback? onComplete;
  Function(String error)? onError;

  /// Memoized init — prevents race conditions on multiple calls.
  Future<void> init() {
    _initFuture ??= _initInternal();
    return _initFuture!;
  }

  Future<void> _initInternal() async {
    if (_initialized) return;

    // Step 1 — awaitSpeakCompletion WITHOUT await
    // Matches official flutter_tts example exactly
    // Handlers register correctly while this runs in background
    // ignore: unawaited_futures
    _tts.awaitSpeakCompletion(true);

    // Step 2 — Handlers immediately after awaitSpeakCompletion
    _tts.setStartHandler(() {
      debugPrint('TTS started');
    });

    // Word highlight — requires Android 26+ and focus: true on speak()
    // focus: true activates onRangeStart() which drives setProgressHandler
    _tts.setProgressHandler((text, startOffset, endOffset, word) {
      debugPrint('Word: $word');
      onWordSpoken?.call(word);
    });

    // Kept as bonus — not relied on for quiz transition
    // Quiz driven by manual onComplete after speak() returns
    _tts.setCompletionHandler(() {
      debugPrint('TTS completed (handler)');
    });

    _tts.setCancelHandler(() {
      debugPrint('TTS cancelled');
    });

    _tts.setErrorHandler((error) {
      debugPrint('TTS error: $error');
      onError?.call(error.toString());
    });

    // Step 3 — Config after handlers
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

  /// Speaks text and waits until TTS finishes.
  /// focus: true activates onRangeStart() on Android —
  /// required for setProgressHandler word callbacks to fire.
  /// onComplete called manually after speak() returns.
  Future<void> speak(String text) async {
    await init();
    await _tts.stop();

    // focus: true — Android only
    // Activates onRangeStart() which drives setProgressHandler
    // Without this word callbacks may not fire on Android
    if (Platform.isAndroid) {
      await _tts.speak(text, focus: true);
    } else {
      await _tts.speak(text);
    }

    debugPrint('TTS speak() returned — calling onComplete manually');
    onComplete?.call();
  }

  Future<void> stop() async {
    await _tts.stop();
  }

  Future<void> dispose() async {
    await _tts.stop();
    _initialized = false;
    _initFuture = null;
  }
}