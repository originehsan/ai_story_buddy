import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/animation_utils.dart';
import '../../models/quiz_state.dart';

/// Single quiz option tile with shake animation on wrong answer.
/// Each tile has its own color personality — feels like a game,
/// not a form. Shake uses pure sin() math — zero package dependency.
/// Haptic feedback via Flutter's built-in HapticFeedback class.
class OptionTile extends StatefulWidget {
  final String option;
  final String correctAnswer;
  final QuizState quizState;
  final VoidCallback onTap;
  final int index;
  final int total;

  const OptionTile({
    super.key,
    required this.option,
    required this.correctAnswer,
    required this.quizState,
    required this.onTap,
    required this.index,
    required this.total,
  });

  @override
  State<OptionTile> createState() => _OptionTileState();
}

class _OptionTileState extends State<OptionTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _shakeAnimation;
  late final Animation<double> _staggerAnimation;

  // Each option gets its own color — index determines which
  static const List<Color> _backgrounds = [
    AppColors.optionA,
    AppColors.optionB,
    AppColors.optionC,
    AppColors.optionD,
  ];

  static const List<Color> _borders = [
    AppColors.optionABorder,
    AppColors.optionBBorder,
    AppColors.optionCBorder,
    AppColors.optionDBorder,
  ];

  // CupertinoIcons for each option — no emojis, clean and professional
  static const List<IconData> _optionIcons = [
    Icons.circle_outlined,
    Icons.change_history_rounded,
    Icons.crop_square_rounded,
    Icons.star_border_rounded,
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: AppDimensions.animationNormal),
    );

    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: AnimationUtils.staggerInterval(
          widget.index,
          widget.total,
        ),
      ),
    );

    _staggerAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: AnimationUtils.staggerInterval(
          widget.index,
          widget.total,
        ),
      ),
    );

    _controller.forward();
  }

  @override
  void didUpdateWidget(OptionTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isThisWrongSelection) {
      _triggerShake();
    }
  }

  Future<void> _triggerShake() async {
    await HapticFeedback.mediumImpact();
    await _controller.forward(from: 0);
    await _controller.reverse();
  }

  bool get _isThisCorrectOption =>
      widget.option == widget.correctAnswer;

  bool get _isThisWrongSelection =>
      widget.quizState is QuizWrong &&
      (widget.quizState as QuizWrong).selectedOption == widget.option;

  // Index clamped so it wraps for 5+ options
  int get _colorIndex => widget.index % _backgrounds.length;

  Color _getTileColor() {
    if (widget.quizState is QuizCorrect) {
      return _isThisCorrectOption
          ? AppColors.correct.withValues(alpha: 0.2)
          : _backgrounds[_colorIndex].withValues(alpha: 0.5);
    }
    if (_isThisWrongSelection) {
      return AppColors.wrong.withValues(alpha: 0.15);
    }
    // Default — each option has its own soft color
    return _backgrounds[_colorIndex];
  }

  Color _getBorderColor() {
    if (widget.quizState is QuizCorrect) {
      return _isThisCorrectOption
          ? AppColors.correct
          : _borders[_colorIndex].withValues(alpha: 0.3);
    }
    if (_isThisWrongSelection) return AppColors.wrong;
    return _borders[_colorIndex];
  }

  IconData _getStatusIcon() {
    if (widget.quizState is QuizCorrect && _isThisCorrectOption) {
      return Icons.check_circle_rounded;
    }
    if (_isThisWrongSelection) {
      return Icons.cancel_rounded;
    }
    return _optionIcons[_colorIndex];
  }

  Color _getStatusIconColor() {
    if (widget.quizState is QuizCorrect && _isThisCorrectOption) {
      return AppColors.correct;
    }
    if (_isThisWrongSelection) return AppColors.wrong;
    return _borders[_colorIndex];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final shakeOffset = _isThisWrongSelection
            ? AnimationUtils.shakeOffset(_shakeAnimation.value)
            : 0.0;

        return Transform.translate(
          offset: Offset(shakeOffset, 0),
          child: FadeTransition(
            opacity: _staggerAnimation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.3),
                end: Offset.zero,
              ).animate(_staggerAnimation),
              child: child,
            ),
          ),
        );
      },
      child: GestureDetector(
        onTap: widget.quizState is QuizCorrect ? null : widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          // Minimum height — large tap target for small fingers
          constraints: const BoxConstraints(
            minHeight: AppDimensions.optionHeight,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingM,
            vertical: AppDimensions.paddingM,
          ),
          decoration: BoxDecoration(
            color: _getTileColor(),
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            border: Border.all(
              color: _getBorderColor(),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: _borders[_colorIndex].withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Option shape icon at top — distinct per tile
              Icon(
                _getStatusIcon(),
                color: _getStatusIconColor(),
                size: 24,
              ),

              const SizedBox(height: AppDimensions.paddingXS),

              // Option text — centered in tile
              Text(
                widget.option,
                style: AppTextStyles.option.copyWith(
                  color: widget.quizState is QuizCorrect &&
                          !_isThisCorrectOption
                      ? AppColors.textLight
                      : AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}