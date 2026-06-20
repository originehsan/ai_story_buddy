import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../core/constants/app_constants.dart';
import '../core/constants/api_config.dart';
import '../core/utils/audio_cache_utils.dart';

/// Handles all communication with the ElevenLabs Text-to-Speech API.
/// Implements a cache-first strategy to avoid redundant API calls
/// and ensure smooth experience on low-connectivity networks.
class ElevenLabsService {
  /// Fetches audio for the given [text] from ElevenLabs API.
  /// Returns the local file path of the cached audio.
  ///
  /// Cache-first strategy:
  /// 1. Check if audio is already cached on device
  /// 2. If yes — return cached file path immediately
  /// 3. If no  — fetch from API, cache bytes, return file path
  Future<String> fetchAudio(String text) async {
    // Return cached audio if available — avoids redundant API calls
    if (await AudioCacheUtils.cacheExists()) {
      debugPrint('✅ Using cached ElevenLabs audio');
      return AudioCacheUtils.getCachedFilePath();
    }

    final uri = Uri.parse(
      '${AppConstants.elevenLabsBaseUrl}/text-to-speech/${AppConstants.elevenLabsVoiceId}',
    );
      debugPrint('🔄 Fetching from ElevenLabs API...');
    final response = await http.post(
      uri,
      headers: {
        'xi-api-key': elevenLabsApiKey,
        'Content-Type': 'application/json',
        'Accept': 'audio/mpeg',
      },
      body: jsonEncode({
        'text': text,
        'model_id': AppConstants.elevenLabsModel,
        'voice_settings': {
          'stability': AppConstants.voiceStability,
          'similarity_boost': AppConstants.voiceSimilarityBoost,
        },
      }),
    );

    if (response.statusCode == 200) {
      debugPrint('✅ ElevenLabs fetch successful');
      final bytes = response.bodyBytes;
      await AudioCacheUtils.saveAudioBytes(bytes);
      return AudioCacheUtils.getCachedFilePath();
    }
    debugPrint('❌ ElevenLabs failed: ${response.statusCode}');
    throw Exception(
      'ElevenLabs API error: ${response.statusCode} — ${response.body}',
    );
  }

  /// Clears cached audio — forces fresh fetch on next play.
  Future<void> clearCache() async {
    await AudioCacheUtils.clearCache();
  }
}