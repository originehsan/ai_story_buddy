import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/foundation.dart';
import '../core/constants/app_strings.dart';
import '../models/audio_state.dart';
import '../services/elevenlabs_service.dart';
import '../services/tts_service.dart';

/// Manages all audio playback logic and state transitions.
/// Tries ElevenLabs first — falls back to device TTS if unavailable.
/// TTS completion detected by awaiting speak() directly —
/// awaitSpeakCompletion(true) makes speak() block until done.
/// onComplete called manually in TtsService after speak() returns.
/// Word highlight fires via setProgressHandler when supported.
class AudioNotifier extends Notifier<AudioState> {
  late final ElevenLabsService _elevenLabs;
  late final TtsService _tts;
  late final AudioPlayer _player;

  @override
  AudioState build() {
    _elevenLabs = ElevenLabsService();
    _tts = TtsService();
    _player = AudioPlayer();

    // Wire callbacks before init
    _tts.onWordSpoken = (word) {
      if (state is AudioPlaying) {
        state = AudioPlaying(currentWord: word);
      }
    };

    // onComplete fired manually in TtsService.speak()
    // after awaitSpeakCompletion(true) — reliable on all devices
    _tts.onComplete = () {
      debugPrint('onComplete received — setting AudioDone');
      if (state is AudioPlaying) {
        state = const AudioDone();
      }
    };

    _tts.onError = (error) {
      debugPrint('TTS error: $error');
      state = AudioError(AppStrings.audioError);
    };

    // Init in background — build() must be synchronous
    Future.microtask(() => _tts.init());

    ref.onDispose(() {
      _player.dispose();
      _tts.dispose();
    });

    return const AudioIdle();
  }

  Future<void> play(String text) async {
    state = const AudioLoading();

    try {
      // Attempt ElevenLabs first
      final filePath = await _elevenLabs.fetchAudio(text);
      await _player.setFilePath(filePath);

      state = const AudioPlaying();
      await _player.play();

      await _player.playerStateStream.firstWhere(
        (s) => s.processingState == ProcessingState.completed,
      );

      debugPrint('just_audio completed');
      state = const AudioDone();

    } catch (_) {
      try {
        // Set playing BEFORE speak()
        state = const AudioPlaying();

        // speak() blocks until TTS finishes — then calls onComplete
        // manually — quiz appears reliably after this returns
        await _tts.speak(text);

      } catch (e) {
        debugPrint('TTS error: $e');
        state = AudioError(AppStrings.audioError);
      }
    }
  }

  Future<void> stop() async {
    await _player.stop();
    await _tts.stop();
    state = const AudioIdle();
  }

  Future<void> retry(String text) async {
    await _elevenLabs.clearCache();
    await play(text);
  }
}

final audioProvider = NotifierProvider<AudioNotifier, AudioState>(
  AudioNotifier.new,
);