/// Sealed class representing all possible audio playback states.
/// Exhaustive pattern matching ensures every state is handled in the UI.
sealed class AudioState {
  const AudioState();
}

/// Initial state — no audio loaded or played yet.
class AudioIdle extends AudioState {
  const AudioIdle();
}

/// Fetching audio from ElevenLabs API or preparing device TTS.
class AudioLoading extends AudioState {
  const AudioLoading();
}

/// Audio is actively playing.
/// [currentWord] is updated by flutter_tts progress handler
/// to drive word-by-word highlight in the story card.
class AudioPlaying extends AudioState {
  final String currentWord;
  const AudioPlaying({this.currentWord = ''});
}

/// Audio finished playing successfully.
/// Triggers quiz section reveal.
class AudioDone extends AudioState {
  const AudioDone();
}

/// Audio failed to load or play.
/// [message] is shown to the user with a retry option.
class AudioError extends AudioState {
  final String message;
  const AudioError(this.message);
}