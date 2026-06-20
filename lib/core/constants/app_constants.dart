/// App-wide configuration constants.
abstract final class AppConstants {
  // ElevenLabs API
  static const String elevenLabsBaseUrl = 'https://api.elevenlabs.io/v1';
  static const String elevenLabsVoiceId =
      '21m00Tcm4TlvDq8ikWAM'; // Charlotte — warm storyteller voice
  static const String elevenLabsModel = 'eleven_multilingual_v2';

  // Audio cache
  static const String audioCacheFileName = 'pip_story_audio.mp3';

  // Shake animation
  static const double shakeDistance = 8.0;

  // Quiz option stagger delay
  static const int staggerDelayMs = 80;

  // Confetti particles
  static const int confettiCount = 60;

  // ElevenLabs voice settings — tuned for warm storytelling tone
  static const double voiceStability = 0.75;
  static const double voiceSimilarityBoost = 0.85;
}
