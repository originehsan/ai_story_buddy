import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import '../constants/app_constants.dart';

/// Handles caching of ElevenLabs audio to avoid redundant API calls.
/// Audio is cached to device temp storage and reused across sessions.
class AudioCacheUtils {
  /// Returns the full path to the cached audio file.
  static Future<String> _getCachePath() async {
    final dir = await getTemporaryDirectory();
    return '${dir.path}/${AppConstants.audioCacheFileName}';
  }

  /// Returns true if a cached audio file already exists.
  static Future<bool> cacheExists() async {
    final path = await _getCachePath();
    return File(path).exists();
  }

  /// Saves raw audio bytes from ElevenLabs API to device cache.
  static Future<void> saveAudioBytes(Uint8List bytes) async {
    final path = await _getCachePath();
    await File(path).writeAsBytes(bytes);
  }

  /// Returns the cached audio file path for playback.
  /// Always call [cacheExists] before calling this.
  static Future<String> getCachedFilePath() async {
    return _getCachePath();
  }

  /// Clears the cached audio file.
  /// Called when a fresh fetch is needed.
  static Future<void> clearCache() async {
    final path = await _getCachePath();
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}