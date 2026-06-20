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
/// Sound wave rings pulse during AudioPlaying — visual cue
/// that buddy is actually speaking to the child.
class BuddyWidget extends StatefulWidget {
  final AudioState audioState;
  final QuizState? quizState;

  const BuddyWidget({super.key, required this.audioState, this.quizState});

  @override
  State<BuddyWidget> createState() => _BuddyWidgetState();
}

class _BuddyWidgetState extends State<BuddyWidget>
    with TickerProviderStateMixin {
  late final AnimationController _lottieController;
  late final AnimationController _pulseController;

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
    _lottieController = AnimationController(vsync: this);

    // Pulse controller for sound wave rings
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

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
      _pulseController.stop();
      return;
    }
    switch (widget.audioState) {
      case AudioLoading():
        _playTalking();
        _pulseController.repeat();
      case AudioPlaying():
        _playTalking();
        _pulseController.repeat();
      case AudioDone():
      case AudioError():
        _playIdle();
        _pulseController.stop();
        _pulseController.reset();
      default:
        _playIdle();
        _pulseController.stop();
        _pulseController.reset();
    }
  }

  void _playIdle() {
    _lottieController.duration = Duration(
      milliseconds: ((_idleEnd - _idleStart) / _fps * 1000).round(),
    );
    _lottieController.repeat(min: _idleStart / 148, max: _idleEnd / 148);
  }

  void _playTalking() {
    _lottieController.duration = Duration(
      milliseconds: ((_talkingEnd - _talkingStart) / _fps * 1000).round(),
    );
    _lottieController.repeat(min: _talkingStart / 148, max: _talkingEnd / 148);
  }

  void _playCelebrate() {
    _lottieController.duration = Duration(
      milliseconds: ((_celebEnd - _celebStart) / _fps * 1000).round(),
    );
    _lottieController.repeat(min: _celebStart / 148, max: _celebEnd / 148);
  }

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

  bool get _isSpeaking =>
      widget.audioState is AudioPlaying ||
      widget.audioState is AudioLoading;

  @override
  void dispose() {
    _lottieController.dispose();
    _pulseController.dispose();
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
          // Speech bubble
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _SpeechBubble(
              key: ValueKey(speechText),
              text: speechText,
              isSuccess: isSuccess,
            ),
          ),

          const SizedBox(height: AppDimensions.paddingS),

          // Buddy with portal glow + sound wave rings
          Stack(
            alignment: Alignment.center,
            children: [
              // Sound wave rings — only during speaking
              if (_isSpeaking)
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, _) {
                    return CustomPaint(
                      size: Size(
                        AppDimensions.buddySize + 100,
                        AppDimensions.buddySize + 100,
                      ),
                      painter: _SoundWavePainter(
                        progress: _pulseController.value,
                        color: AppColors.primary,
                      ),
                    );
                  },
                ),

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
                controller: _lottieController,
                width: AppDimensions.buddySize,
                height: AppDimensions.buddySize,
                fit: BoxFit.contain,
                onLoaded: (composition) {
                  _lottieController.duration = composition.duration;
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

/// Draws 3 concentric pulsing sound wave rings around buddy.
/// Rings expand outward and fade — classic speaking indicator.
/// Pure CustomPainter — zero packages needed.
class _SoundWavePainter extends CustomPainter {
  final double progress;
  final Color color;

  const _SoundWavePainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;
    final minRadius = maxRadius * 0.55;

    // Draw 3 rings with staggered phase
    for (int i = 0; i < 3; i++) {
      final phase = (progress + i / 3) % 1.0;
      final radius = minRadius + (maxRadius - minRadius) * phase;
      final opacity = (1.0 - phase) * 0.5;

      final paint = Paint()
        ..color = color.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_SoundWavePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Speech bubble widget — appears above buddy.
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

        // Bubble tail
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