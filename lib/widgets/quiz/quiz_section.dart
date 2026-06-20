import 'package:ai_story_buddy/models/quiz_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/quiz_state.dart';
import '../../providers/quiz_provider.dart';
import '../../widgets/quiz/confetti_painter.dart';
import '../../widgets/quiz/option_tile.dart';

/// Quiz section that reveals after audio completes.
/// Options rendered in 2x2 grid — feels like a game, not a form.
/// Grid adapts to 3 or 5 options automatically via Wrap widget.
/// Confetti isolated in RepaintBoundary — no cascade repaints.
class QuizSection extends ConsumerStatefulWidget {
  const QuizSection({super.key});

  @override
  ConsumerState<QuizSection> createState() => _QuizSectionState();
}

class _QuizSectionState extends ConsumerState<QuizSection>
    with TickerProviderStateMixin {
  late final AnimationController _slideController;
  late final AnimationController _confettiController;
  late final Animation<Offset> _slideAnimation;
  late List<ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();

    _slideController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: AppDimensions.animationNormal),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutBack),
        );

    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4), // 4 seconds — kids enjoy longer
    );

    _particles = [];
    _slideController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _triggerConfetti() {
    setState(() {
      _particles = generateParticles();
    });
    _confettiController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizProvider);
    final question = ref.read(quizProvider.notifier).question;

    ref.listen(quizProvider, (previous, next) {
      if (next is QuizCorrect && previous is! QuizCorrect) {
        _triggerConfetti();
      }
    });

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _slideController,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppDimensions.paddingL),

                // Question rendered from JSON — not hardcoded
                // Buddy avatar beside question makes it feel personal
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Small buddy avatar beside question
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withValues(alpha: 0.15),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.smart_toy_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ),

                    const SizedBox(width: AppDimensions.paddingS),

                    // Question text
                    Expanded(
                      child: Text(
                        question.question,
                        style: AppTextStyles.question,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppDimensions.paddingL),

                // 2x2 grid — feels like a game, not a form
                // Wrap handles 3, 4, or 5 options automatically
                // Each option gets its own color personality
                _buildOptionGrid(question, quizState),

                // Success state
                if (quizState is QuizCorrect) ...[
                  const SizedBox(height: AppDimensions.paddingL),
                  _buildSuccessState(),
                ],
              ],
            ),

            // Confetti isolated — never triggers quiz card rebuilds
            if (_particles.isNotEmpty)
              Positioned.fill(
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _confettiController,
                    builder: (context, _) {
                      return CustomPaint(
                        painter: ConfettiPainter(
                          animation: _confettiController,
                          particles: _particles,
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 2x2 grid using Wrap — handles any option count (3, 4, 5)
  /// without code changes. Each tile sized to half screen width.
  Widget _buildOptionGrid(QuizQuestion question, QuizState quizState) {
    final screenWidth = MediaQuery.of(context).size.width;
    // Account for screen padding and gap between tiles
    final tileWidth =
        (screenWidth - AppDimensions.paddingM * 2 - AppDimensions.paddingS) / 2;

    return Wrap(
      spacing: AppDimensions.paddingS,
      runSpacing: AppDimensions.paddingS,
      children: question.options.asMap().entries.map<Widget>((entry) {
        final index = entry.key;
        final option = entry.value;

        return SizedBox(
          width: tileWidth,
          child: OptionTile(
            option: option,
            correctAnswer: question.answer,
            quizState: quizState,
            index: index,
            total: question.options.length,
            onTap: () => ref.read(quizProvider.notifier).selectOption(option),
          ),
        );
      }).toList(),
    );
  }

  /// Success state — centered, large, impossible to miss.
  Widget _buildSuccessState() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.successGold.withValues(alpha: 0.2),
            AppColors.correct.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.successGold, width: 2),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.star_rounded,
            color: AppColors.successGold,
            size: 48,
          ),
          const SizedBox(height: AppDimensions.paddingS),
          Text(
            AppStrings.successTitle,
            style: AppTextStyles.successTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.paddingXS),
          Text(
            AppStrings.successMessage,
            style: AppTextStyles.successMessage,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
