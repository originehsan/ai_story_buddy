/// Sealed class representing all possible quiz interaction states.
/// Exhaustive pattern matching ensures every state is handled in the UI.
sealed class QuizState {
  const QuizState();
}

/// Quiz is hidden — audio has not finished yet.
class QuizHidden extends QuizState {
  const QuizHidden();
}

/// Quiz is visible and waiting for the child to answer.
class QuizVisible extends QuizState {
  const QuizVisible();
}

/// Child selected a wrong answer.
/// [selectedOption] drives the shake animation on the tapped tile.
class QuizWrong extends QuizState {
  final String selectedOption;
  const QuizWrong(this.selectedOption);
}

/// Child selected the correct answer.
/// Triggers confetti, buddy celebration and success message.
class QuizCorrect extends QuizState {
  const QuizCorrect();
}