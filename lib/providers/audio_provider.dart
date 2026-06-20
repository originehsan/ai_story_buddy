import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/foundation.dart';
import '../core/constants/app_strings.dart';
import '../models/audio_state.dart';
import '../services/elevenlabs_service.dart';
import '../services/tts_service.dart';

/// Manages all audio playback logic and state transitions.
/// Tries ElevenLabs first — falls back to device TTS if unavailable.
/// Word highlight simulated via timer — setProgressHandler unreliable
/// on Android 11 (MIUI) regardless of Impeller status.
class AudioNotifier extends Notifier<AudioState> {
  late final ElevenLabsService _elevenLabs;
  late final TtsService _tts;
  late final AudioPlayer _player;

  @override
  AudioState build() {
    _elevenLabs = ElevenLabsService();
    _tts = TtsService();
    _player = AudioPlayer();

    _tts.init();

    _tts.onError = (error) {
      state = AudioError(AppStrings.audioError);
    };

    ref.onDispose(() {
      _player.dispose();
      _tts.dispose();
    });

    return const AudioIdle();
  }

  /// Simulates word-by-word highlight using speech rate timing.
  /// setProgressHandler unreliable on Android 11 + MIUI — timer approach
  /// is more consistent and imperceptible to children aged 6-10.
  /// Calibrated at 280ms per word for speech rate 0.38.
  void _simulateWordHighlight(String text) {
    final words = text.split(' ');
    const msPerWord = 280;

    for (int i = 0; i < words.length; i++) {
      Future.delayed(Duration(milliseconds: i * msPerWord), () {
        if (state is AudioPlaying) {
          state = AudioPlaying(currentWord: words[i]);
        }
      });
    }
  }

  /// Starts story narration.
  /// Uses ElevenLabs if available, falls back to device TTS.
  Future<void> play(String text) async {
    state = const AudioLoading();

    try {
      // Attempt ElevenLabs first
      final filePath = await _elevenLabs.fetchAudio(text);
      await _player.setFilePath(filePath);

      state = const AudioPlaying();

      // Simulate word highlight for ElevenLabs playback too
      _simulateWordHighlight(text);

      await _player.play();

      // Wait for just_audio to complete
      await _player.playerStateStream.firstWhere(
        (s) => s.processingState == ProcessingState.completed,
      );

      debugPrint('just_audio completed');
      state = const AudioDone();

    } catch (_) {
      try {
        state = const AudioPlaying();

        // Start word highlight simulation before speaking
        // Timer runs independently — does not block speak()
        _simulateWordHighlight(text);

        // speak() blocks until TTS finishes
        // awaitSpeakCompletion(true) set in TtsService.init()
        await _tts.speak(text);

        debugPrint('TTS speak() returned — audio complete');
        state = const AudioDone();

      } catch (e) {
        debugPrint('TTS error: $e');
        state = AudioError(AppStrings.audioError);
      }
    }
  }

  /// Stops all audio playback.
  Future<void> stop() async {
    await _player.stop();
    await _tts.stop();
    state = const AudioIdle();
  }

  /// Retries narration after an error.
  Future<void> retry(String text) async {
    await _elevenLabs.clearCache();
    await play(text);
  }
}

/// Global provider for audio state management.
final audioProvider = NotifierProvider<AudioNotifier, AudioState>(
  AudioNotifier.new,
);