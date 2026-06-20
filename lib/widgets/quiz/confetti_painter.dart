import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';

/// Custom confetti particle system using CustomPainter.
/// Zero external package dependency — lightweight and
/// fully controllable. Isolated in RepaintBoundary
/// to avoid cascading repaints on quiz card.
class ConfettiPainter extends CustomPainter {
  final Animation<double> animation;
  final List<ConfettiParticle> particles;

  ConfettiPainter({
    required this.animation,
    required this.particles,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    for (final particle in particles) {
      final progress = animation.value;

      final x = particle.x * size.width +
          sin(progress * pi * 2 + particle.phase) * 30;
      final y = progress * size.height * 1.2 + particle.startY;

      final opacity = (1 - progress).clamp(0.0, 1.0);

      paint.color = particle.color.withValues(alpha: opacity);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * pi * 4 + particle.phase);

      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: particle.size,
          height: particle.size * 0.4,
        ),
        paint,
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter oldDelegate) => true;
}

/// Generates confetti particles for the celebration burst.
List<ConfettiParticle> generateParticles() {
  final random = Random();
  return List.generate(AppConstants.confettiCount, (_) {
    return ConfettiParticle(
      x: random.nextDouble(),
      startY: -random.nextDouble() * 200,
      phase: random.nextDouble() * pi * 2,
      size: random.nextDouble() * 10 + 6,
      color: AppColors.confetti[
          random.nextInt(AppColors.confetti.length)],
    );
  });
}

class ConfettiParticle {
  final double x;
  final double startY;
  final double phase;
  final double size;
  final Color color;

  const ConfettiParticle({
    required this.x,
    required this.startY,
    required this.phase,
    required this.size,
    required this.color,
  });
}