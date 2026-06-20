import 'dart:math';
import 'package:flutter/animation.dart';
import '../constants/app_constants.dart';
import '../constants/app_dimensions.dart';

/// Pure animation math helpers.
/// Centralised so animation behaviour is consistent across widgets.
class AnimationUtils {
  /// Calculates horizontal shake offset using a sine wave.
  /// Used for wrong answer feedback on quiz option tiles.
  static double shakeOffset(double value) =>
      sin(value * pi * 8) * AppConstants.shakeDistance;

  /// Generates a staggered animation interval for a given index.
  /// Used to reveal quiz options one by one with a cascading effect.
  static Interval staggerInterval(int index, int total) => Interval(
        index / total * 0.6,
        (index + 1) / total * 0.6 + 0.4,
        curve: Curves.easeOutBack,
      );

  /// Standard bounce curve for kid-friendly feel.
  static const Curve bounceCurve = Curves.easeOutBack;

  /// Standard fade curve for smooth reveals.
  static const Curve fadeCurve = Curves.easeOut;

  /// Slide transition for quiz section reveal from bottom.
  static Offset slideBegin = const Offset(0, 0.3);
  static const Offset slideEnd = Offset.zero;

  /// Returns animation duration based on [AppDimensions] values.
  static Duration fast()   => const Duration(milliseconds: AppDimensions.animationFast);
  static Duration normal() => const Duration(milliseconds: AppDimensions.animationNormal);
  static Duration slow()   => const Duration(milliseconds: AppDimensions.animationSlow);
}