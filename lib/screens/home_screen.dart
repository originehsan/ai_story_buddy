import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_dimensions.dart';
import '../core/constants/app_strings.dart';
import '../models/audio_state.dart';
import '../models/quiz_state.dart';
import '../providers/audio_provider.dart';
import '../providers/quiz_provider.dart';
import '../widgets/common/peblo_app_bar.dart';
import '../widgets/common/peblo_button.dart';
import '../widgets/story/buddy_widget.dart';
import '../widgets/story/story_card.dart';
import '../widgets/quiz/quiz_section.dart';

/// Single screen assembling all components.
/// Zero business logic — pure assembly of reusable widgets.
/// State managed entirely by Riverpod providers.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioState = ref.watch(audioProvider);
    final quizState = ref.watch(quizProvider);

    // Show quiz when audio finishes
    ref.listen(audioProvider, (previous, next) {
      if (next is AudioDone && previous is! AudioDone) {
        ref.read(quizProvider.notifier).showQuiz();
      }
    });

    final isSuccess = quizState is QuizCorrect;

    return Scaffold(
      // Transparent so gradient shows through
      backgroundColor: Colors.transparent,
      appBar: const PebloAppBar(),
      body: Stack(
        children: [
          // Layer 1 — gradient background
          // Top half dark purple night sky, bottom half warm cream
          _buildBackground(context, isSuccess),

          // Layer 2 — star particles on top half only
          const _StarBackground(),

          // Layer 3 — scrollable content
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingM,
              vertical: AppDimensions.paddingS,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Status pill — tells child what mode app is in
                _buildStatusPill(audioState, quizState),

                const SizedBox(height: AppDimensions.paddingM),

                // Buddy character with portal glow + speech bubble
                Center(
                  child: BuddyWidget(
                    audioState: audioState,
                    quizState: quizState,
                  ),
                ),

                const SizedBox(height: AppDimensions.paddingM),

                // Story text card — parchment style
                StoryCard(audioState: audioState),

                const SizedBox(height: AppDimensions.paddingL),

                // Read Me a Story button
                _buildButton(context, ref, audioState, quizState),

                // Quiz section — smoothly reveals after audio ends
                if (quizState is! QuizHidden) ...[
                  const SizedBox(height: AppDimensions.paddingL),
                  const QuizSection(),
                ],

                const SizedBox(height: AppDimensions.paddingXL),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Gradient background — dark purple top, warm cream bottom.
  /// On success the whole background warms to gold briefly.
  Widget _buildBackground(BuildContext context, bool isSuccess) {
    final height = MediaQuery.of(context).size.height;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.45, 0.45, 1.0],
          colors: isSuccess
              ? [
                  AppColors.successGold,
                  AppColors.successGold,
                  AppColors.background,
                  AppColors.background,
                ]
              : [
                  AppColors.headerTop,
                  AppColors.headerBottom,
                  AppColors.background,
                  AppColors.background,
                ],
        ),
      ),
    );
  }

  /// Status pill — "Story Time" / "Quiz Time" / "You Did It"
  /// Gives child clear context of what is happening.
  Widget _buildStatusPill(AudioState audioState, QuizState quizState) {
    final String label;
    final Color color;

    if (quizState is QuizCorrect) {
      label = AppStrings.statusSuccess;
      color = AppColors.successGold;
    } else if (quizState is! QuizHidden) {
      label = AppStrings.statusQuiz;
      color = AppColors.primary;
    } else {
      label = AppStrings.statusStory;
      color = AppColors.dark;
    }

    return Center(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: Container(
          key: ValueKey(label),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingM,
            vertical: AppDimensions.paddingXS,
          ),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
            border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textWhite,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButton(
    BuildContext context,
    WidgetRef ref,
    AudioState audioState,
    QuizState quizState,
  ) {
    final isLoading = audioState is AudioLoading;
    final isPlaying = audioState is AudioPlaying;
    final isError = audioState is AudioError;
    final isSuccess = quizState is QuizCorrect;

    final isDisabled = isLoading || isPlaying;

    return PebloButton(
      label: isError
          ? AppStrings.retryButton
          : isSuccess
          ? AppStrings.readAgainButton
          : AppStrings.readButton,
      icon: isError ? Icons.refresh_rounded : Icons.volume_up_rounded,
      isLoading: isLoading,
      onTap: isDisabled
          ? null
          : () {
              if (isError) {
                ref.read(audioProvider.notifier).retry(AppStrings.storyText);
              } else {
                ref.read(quizProvider.notifier).reset();
                ref.read(audioProvider.notifier).play(AppStrings.storyText);
              }
            },
      backgroundColor: isError ? AppColors.wrong : AppColors.primary,
    );
  }
}

/// Lightweight star background painted on top purple half only.
/// Uses CustomPainter — zero packages, ~1KB memory overhead.
/// RepaintBoundary isolates star animation from rest of UI.
class _StarBackground extends StatefulWidget {
  const _StarBackground();

  @override
  State<_StarBackground> createState() => _StarBackgroundState();
}

class _StarBackgroundState extends State<_StarBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    // Stars only in top 45% — purple section
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            size: Size(MediaQuery.of(context).size.width, height * 0.45),
            painter: _StarPainter(progress: _controller.value),
          );
        },
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  final double progress;

  const _StarPainter({required this.progress});

  // Fixed star positions — no Random() in paint() for performance
  static const List<List<double>> _stars = [
    [0.08, 0.15],
    [0.22, 0.08],
    [0.45, 0.20],
    [0.60, 0.05],
    [0.75, 0.18],
    [0.88, 0.10],
    [0.15, 0.40],
    [0.35, 0.35],
    [0.55, 0.45],
    [0.70, 0.38],
    [0.90, 0.42],
    [0.28, 0.22],
    [0.82, 0.28],
    [0.50, 0.12],
    [0.95, 0.25],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;

    for (int i = 0; i < _stars.length; i++) {
      // Each star pulses at different phase
      final opacity = 0.4 + 0.6 * sin(progress * pi + i * 0.8).abs();
      final radius = 1.5 + sin(progress * pi + i * 0.5).abs();

      paint.color = Colors.white.withValues(alpha: opacity);
      canvas.drawCircle(
        Offset(_stars[i][0] * size.width, _stars[i][1] * size.height),
        radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
