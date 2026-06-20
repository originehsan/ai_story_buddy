import 'package:ai_story_buddy/core/constants/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/quiz_model.dart';
import '../models/quiz_state.dart';

/// Manages all quiz interaction state.
/// Quiz data is driven entirely from JSON — no hardcoded questions.
class QuizNotifier extends Notifier<QuizState> {
  late QuizQuestion _question;
  final FlutterTts _tts = FlutterTts(); // ADD THIS

  @override
  QuizState build() {
    // Load quiz from JSON — simulates backend response
    _question = QuizQuestion.fromJson(QuizQuestion.mockJson);
    return const QuizHidden();
  }

  /// Returns the current quiz question.
  QuizQuestion get question => _question;

  /// Reveals the quiz after audio completes.
  void showQuiz() {
    state = const QuizVisible();
  }

  /// Handles option tap from the child.
  /// Checks against answer from JSON — not hardcoded.
  void selectOption(String selected) {
    if (state is QuizCorrect) return;

    if (selected == _question.answer) {
      state = const QuizCorrect();
       _tts.speak(AppStrings.correctAnswer);
    } else {
      state = QuizWrong(selected);

      // Reset to visible after shake animation completes
      Future.delayed(
        const Duration(milliseconds: 600),
        () {
          if (state is QuizWrong) {
            state = const QuizVisible();
          }
        },
      );
    }
  }

  /// Resets quiz to initial hidden state.
  void reset() {
    state = const QuizHidden();
  }
}

/// Global provider for quiz state management.
final quizProvider = NotifierProvider<QuizNotifier, QuizState>(
  QuizNotifier.new,
);