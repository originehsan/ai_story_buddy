/// All spacing, sizing and radius values in one place.
/// Tap targets minimum 60px for small fingers (ages 6-10).
abstract final class AppDimensions {
  // Border radius — rounded feels friendly and safe for children
  static const double radiusSmall = 12.0;
  static const double radiusMedium = 20.0;
  static const double radiusLarge = 32.0;

  // Padding
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;

  // Buddy character
  static const double buddySize = 200.0;

  // Button — 60px minimum tap target for small fingers
  static const double buttonHeight = 60.0;

  // Option tile — large tap target for children
  static const double optionHeight = 64.0;

  // Story card
  static const double storyCardMinHeight = 120.0;

  // Animation durations — 350ms sweet spot for children
  static const int animationFast = 200;
  static const int animationNormal = 350;
  static const int animationSlow = 500;
}
