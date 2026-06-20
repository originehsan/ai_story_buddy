import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/audio_state.dart';
import '../../models/quiz_state.dart';

/// Animated buddy character with 3 distinct states.
/// Portal glow and speech bubble make buddy feel alive.
/// Uses a single Lottie JSON with frame-range control
/// to avoid loading multiple animation files.
class BuddyWidget extends StatefulWidget {
  final AudioState audioState;
  final QuizState? quizState;

  const BuddyWidget({super.key, required this.audioState, this.quizState});

  @override
  State<BuddyWidget> createState() => _BuddyWidgetState();
}

class _BuddyWidgetState extends State<BuddyWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const double _fps = 29.97;
  static const double _idleStart = 0;
  static const double _idleEnd = 94;
  static const double _talkingStart = 0;
  static const double _talkingEnd = 61;
  static const double _celebStart = 31;
  static const double _celebEnd = 59;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _playIdle();
  }

  @override
  void didUpdateWidget(BuddyWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.audioState != widget.audioState ||
        oldWidget.quizState != widget.quizState) {
      _updateAnimation();
    }
  }

  void _updateAnimation() {
    if (widget.quizState is QuizCorrect) {
      _playCelebrate();
      return;
    }
    switch (widget.audioState) {
      case AudioLoading():
        _playTalking(); // buddy gets excited while loading
      case AudioPlaying():
        _playTalking();
      case AudioDone():
      case AudioError():
        _playIdle();
      default:
        _playIdle();
    }
  }

  void _playIdle() {
    _controller.duration = Duration(
      milliseconds: ((_idleEnd - _idleStart) / _fps * 1000).round(),
    );
    _controller.repeat(min: _idleStart / 148, max: _idleEnd / 148);
  }

  void _playTalking() {
    _controller.duration = Duration(
      milliseconds: ((_talkingEnd - _talkingStart) / _fps * 1000).round(),
    );
    _controller.repeat(min: _talkingStart / 148, max: _talkingEnd / 148);
  }

  void _playCelebrate() {
    _controller.duration = Duration(
      milliseconds: ((_celebEnd - _celebStart) / _fps * 1000).round(),
    );
    _controller.repeat(min: _celebStart / 148, max: _celebEnd / 148);
  }

  /// Returns correct speech bubble text based on current state.
  String _getSpeechText() {
    if (widget.quizState is QuizCorrect) return AppStrings.buddyCorrect;
    if (widget.quizState is QuizWrong) return AppStrings.buddyWrong;
    if (widget.quizState is QuizVisible) return AppStrings.buddyQuiz;

    return switch (widget.audioState) {
      AudioLoading() => AppStrings.buddyLoading,
      AudioPlaying() => AppStrings.buddyTalking,
      AudioError() => AppStrings.audioError,
      _ => AppStrings.buddyIdle,
    };
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final speechText = _getSpeechText();
    final isSuccess = widget.quizState is QuizCorrect;

    return RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Speech bubble — appears above buddy
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _SpeechBubble(
              key: ValueKey(speechText),
              text: speechText,
              isSuccess: isSuccess,
            ),
          ),

          const SizedBox(height: AppDimensions.paddingS),

          // Portal glow circle behind buddy
          Stack(
            alignment: Alignment.center,
            children: [
              // Outer glow ring
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: AppDimensions.buddySize + 40,
                height: AppDimensions.buddySize + 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: isSuccess
                        ? [
                            AppColors.successGold.withValues(alpha: 0.4),
                            AppColors.successGold.withValues(alpha: 0.0),
                          ]
                        : [
                            AppColors.buddyGlow.withValues(alpha: 0.6),
                            AppColors.buddyGlow.withValues(alpha: 0.0),
                          ],
                  ),
                ),
              ),

              // Inner spotlight circle
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: AppDimensions.buddySize + 16,
                height: AppDimensions.buddySize + 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSuccess
                      ? AppColors.successGold.withValues(alpha: 0.15)
                      : AppColors.buddyGlow.withValues(alpha: 0.3),
                  border: Border.all(
                    color: isSuccess
                        ? AppColors.successGold.withValues(alpha: 0.5)
                        : AppColors.primary.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
              ),

              // Buddy Lottie animation
              Lottie.asset(
                'assets/animations/buddy.json',
                controller: _controller,
                width: AppDimensions.buddySize,
                height: AppDimensions.buddySize,
                fit: BoxFit.contain,
                onLoaded: (composition) {
                  _controller.duration = composition.duration;
                  _playIdle();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Speech bubble widget — appears above buddy.
/// Tail points downward toward buddy.
class _SpeechBubble extends StatelessWidget {
  final String text;
  final bool isSuccess;

  const _SpeechBubble({super.key, required this.text, required this.isSuccess});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingM,
            vertical: AppDimensions.paddingS,
          ),
          constraints: const BoxConstraints(maxWidth: 260),
          decoration: BoxDecoration(
            color: isSuccess ? AppColors.successGold : AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            boxShadow: [
              BoxShadow(
                color: AppColors.dark.withValues(alpha: 0.12),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(
              color: isSuccess ? AppColors.successGoldText : AppColors.textDark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // Bubble tail — points down toward buddy
        CustomPaint(
          size: const Size(16, 8),
          painter: _BubbleTailPainter(
            color: isSuccess ? AppColors.successGold : AppColors.surface,
          ),
        ),
      ],
    );
  }
}

/// Draws the downward triangle tail of the speech bubble.
class _BubbleTailPainter extends CustomPainter {
  final Color color;
  const _BubbleTailPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BubbleTailPainter oldDelegate) =>
      oldDelegate.color != color;
}
