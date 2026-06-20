import 'dart:math';
import 'package:flutter/material.dart';

/// Child-optimized confetti particle system.
/// Research-based design for ages 6-10:
/// — 5 distinct shapes: stars, circles, hearts, triangles, squares
/// — 80 particles — more = more exciting for kids
/// — Slow floaty fall — child has time to enjoy celebration
/// — Center burst origin — feels like party popper
/// — Stays fully visible until last 30% of animation
/// — Each particle spins and wobbles independently
/// — Bright saturated colors — gold, pink, purple, teal, orange
class ConfettiPainter extends CustomPainter {
  final Animation<double> animation;
  final List<ConfettiParticle> particles;

  ConfettiPainter({
    required this.animation,
    required this.particles,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final progress = animation.value;
    final paint = Paint()..style = PaintingStyle.fill;

    for (final particle in particles) {
      // Burst from center then fall — party popper effect
      final burstX = size.width / 2 +
          particle.burstDirectionX *
              progress *
              size.width *
              0.6 *
              particle.burstSpeed +
          sin(progress * pi * 3 + particle.phase) * particle.swayAmount;

      final burstY = size.height * 0.3 +
          particle.burstDirectionY *
              progress *
              size.height *
              0.3 *
              particle.burstSpeed +
          progress * size.height * 0.5 * particle.fallSpeed;

      // Stay fully visible until last 30% — kids enjoy it longer
      final opacity = progress < 0.7
          ? 1.0
          : ((1.0 - progress) / 0.3).clamp(0.0, 1.0);

      if (opacity <= 0) continue;

      paint.color = particle.color.withValues(alpha: opacity);

      canvas.save();
      canvas.translate(burstX, burstY);
      // Each particle spins at its own speed
      canvas.rotate(progress * pi * particle.spinSpeed);

      // Draw shape based on particle type
      switch (particle.shape) {
        case ConfettiShape.star:
          _drawStar(canvas, paint, particle.size);
        case ConfettiShape.circle:
          canvas.drawCircle(Offset.zero, particle.size / 2, paint);
        case ConfettiShape.heart:
          _drawHeart(canvas, paint, particle.size);
        case ConfettiShape.triangle:
          _drawTriangle(canvas, paint, particle.size);
        case ConfettiShape.square:
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset.zero,
              width: particle.size,
              height: particle.size,
            ),
            paint,
          );
      }

      canvas.restore();
    }
  }

  /// Draws a 5-pointed star — kids love stars most
  void _drawStar(Canvas canvas, Paint paint, double size) {
    final path = Path();
    final outerRadius = size / 2;
    final innerRadius = outerRadius * 0.4;
    const points = 5;

    for (int i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outerRadius : innerRadius;
      final angle = (i * pi / points) - pi / 2;
      final x = radius * cos(angle);
      final y = radius * sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  /// Draws a heart — warm celebratory shape
  void _drawHeart(Canvas canvas, Paint paint, double size) {
    final s = size / 2;
    final path = Path();

    path.moveTo(0, s * 0.3);
    path.cubicTo(-s * 0.1, 0, -s, 0, -s, -s * 0.3);
    path.cubicTo(-s, -s * 0.8, -s * 0.3, -s * 0.9, 0, -s * 0.4);
    path.cubicTo(s * 0.3, -s * 0.9, s, -s * 0.8, s, -s * 0.3);
    path.cubicTo(s, 0, s * 0.1, 0, 0, s * 0.3);
    path.close();

    canvas.drawPath(path, paint);
  }

  /// Draws a triangle — dynamic and energetic
  void _drawTriangle(Canvas canvas, Paint paint, double size) {
    final path = Path();
    final h = size * 0.866;

    path.moveTo(0, -h / 2);
    path.lineTo(size / 2, h / 2);
    path.lineTo(-size / 2, h / 2);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(ConfettiPainter oldDelegate) => true;
}

/// Shape types for confetti particles
enum ConfettiShape {
  star,
  circle,
  heart,
  triangle,
  square,
}

/// Child-optimized color palette
/// Gold = winning, Pink = excitement, Purple = magical,
/// Teal = fun, Orange = energy
const List<Color> _confettiColors = [
  Color(0xFFFFD700), // gold — winning
  Color(0xFFFF69B4), // hot pink — excitement
  Color(0xFF9B59B6), // purple — magical
  Color(0xFF00CED1), // teal — fun
  Color(0xFFFF6B35), // orange — energy
  Color(0xFF2ECC71), // mint green — fresh
  Color(0xFFFF1493), // deep pink — vibrant
  Color(0xFF00BFFF), // sky blue — joyful
];

/// Generates 80 confetti particles optimized for children.
/// Burst from center outward then fall — party popper effect.
List<ConfettiParticle> generateParticles() {
  final random = Random();
  final shapes = ConfettiShape.values;

  return List.generate(80, (_) {
    // Random burst direction — full 360 degrees from center
    final angle = random.nextDouble() * pi * 2;

    return ConfettiParticle(
      // Burst direction from center
      burstDirectionX: cos(angle),
      burstDirectionY: sin(angle) * 0.5 - 0.5, // bias upward initially
      burstSpeed: random.nextDouble() * 0.6 + 0.4,
      // Slow floaty fall — kids enjoy longer
      fallSpeed: random.nextDouble() * 0.3 + 0.2,
      // Gentle sway left/right
      swayAmount: random.nextDouble() * 30 + 10,
      // Random starting phase
      phase: random.nextDouble() * pi * 2,
      // Varied spin speeds — some fast, some slow
      spinSpeed: random.nextDouble() * 4 + 1,
      // Varied sizes — mix of big and small
      size: random.nextDouble() * 12 + 6,
      // Random shape — 5 types
      shape: shapes[random.nextInt(shapes.length)],
      // Bright child-friendly colors
      color: _confettiColors[random.nextInt(_confettiColors.length)],
    );
  });
}

class ConfettiParticle {
  final double burstDirectionX;
  final double burstDirectionY;
  final double burstSpeed;
  final double fallSpeed;
  final double swayAmount;
  final double phase;
  final double spinSpeed;
  final double size;
  final ConfettiShape shape;
  final Color color;

  const ConfettiParticle({
    required this.burstDirectionX,
    required this.burstDirectionY,
    required this.burstSpeed,
    required this.fallSpeed,
    required this.swayAmount,
    required this.phase,
    required this.spinSpeed,
    required this.size,
    required this.shape,
    required this.color,
  });
}