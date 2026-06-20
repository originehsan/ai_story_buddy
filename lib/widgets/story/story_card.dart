import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/audio_state.dart';

/// Displays story text with real-time word-by-word highlight
/// during TTS narration using flutter_tts setProgressHandler.
/// Parchment style with left purple accent border makes it feel
/// like a real storybook page — not a generic card.
class StoryCard extends StatelessWidget {
  final AudioState audioState;

  const StoryCard({
    super.key,
    required this.audioState,
  });

  @override
  Widget build(BuildContext context) {
    final currentWord = switch (audioState) {
      AudioPlaying(:final currentWord) => currentWord,
      _ => '',
    };

    final isError   = audioState is AudioError;
    final isLoading = audioState is AudioLoading;

    return Container(
      decoration: BoxDecoration(
        // Warm parchment gradient — feels like a storybook page
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFBF5), // warm white
            Color(0xFFFFF3E0), // soft cream
          ],
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
        // Left purple accent border — visual anchor for the story
        border: Border(
          left: BorderSide(
            color: AppColors.primary,
            width: 4,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.statusStory,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(AppDimensions.paddingXS),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusSmall,
                    ),
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppDimensions.paddingM),

            // Content — loading / error / story text
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: isLoading
                  ? _buildLoadingState()
                  : isError
                      ? _buildErrorState()
                      : _buildStoryText(currentWord),
            ),
          ],
        ),
      ),
    );
  }

  /// Splits story into words and highlights the current spoken word.
  /// Word highlight uses purple background + white text —
  /// mirrors Peblo's core shared reading feature.
  Widget _buildStoryText(String currentWord) {
    final words = AppStrings.storyText.split(' ');

    return RichText(
      key: const ValueKey('story'),
      text: TextSpan(
        children: words.asMap().entries.map((entry) {
          final word  = entry.value;
          final isHighlighted = word.toLowerCase() ==
                  currentWord.toLowerCase() &&
              currentWord.isNotEmpty;

          return TextSpan(
            text: '$word ',
            style: isHighlighted
                ? AppTextStyles.storyTextHighlight
                : AppTextStyles.storyText,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Row(
      key: const ValueKey('loading'),
      children: [
        const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 2,
          ),
        ),
        const SizedBox(width: AppDimensions.paddingS),
        Text(
          AppStrings.loadingAudio,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Row(
      key: const ValueKey('error'),
      children: [
        const Icon(
          Icons.wifi_off_rounded,
          color: AppColors.wrong,
          size: 18,
        ),
        const SizedBox(width: AppDimensions.paddingS),
        Expanded(
          child: Text(
            AppStrings.audioError,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.wrong,
            ),
          ),
        ),
      ],
    );
  }
}