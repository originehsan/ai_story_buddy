/// All user-facing strings centralised for easy localisation.
/// Language kept simple, warm and encouraging for ages 6-10.
abstract final class AppStrings {
  // App
  static const String appTitle = 'AI Story Buddy';

  // Story
  static const String storyText =
      'Once upon a time, a clever little robot named Pip '
      'lost his shiny blue gear in the Whispering Woods...';

  // Buttons
  static const String readButton  = 'Read Me a Story';
  static const String retryButton = 'Tap to Try Again';
  static const String readAgainButton = 'Read Again!';

  // Audio states
  static const String loadingAudio = 'Just a moment...';
  static const String audioError   = 'Hmm! Let us try that again!';

  // Quiz feedback — encouraging, never discouraging
  static const String correctAnswer = 'You are a Star Reader!';
  static const String wrongAnswer   = 'So close! Try again!';

  // Success
  static const String successTitle   = 'Well Done!';
  static const String successMessage = 'Pip is so happy you found the answer!';

  // Buddy speech bubbles — makes buddy feel alive and personal
  static const String buddyIdle      = 'Ready for an adventure?';
  static const String buddyLoading   = 'Getting the story ready...';
  static const String buddyTalking   = 'Listen carefully!';
  static const String buddyQuiz      = 'Can you answer this?';
  static const String buddyWrong     = 'Almost there, try again!';
  static const String buddyCorrect   = 'You are amazing!';

  // Status pill labels
  static const String statusStory    = 'Story Time';
  static const String statusQuiz     = 'Quiz Time';
  static const String statusSuccess  = 'You Did It';
}