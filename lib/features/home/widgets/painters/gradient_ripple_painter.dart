import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class GradientRipplePainter extends CustomPainter {
  final double progress;
  final Offset tapPosition;
  final List<Color> colors;
  final BorderRadius borderRadius;

  GradientRipplePainter({
    required this.progress,
    required this.tapPosition,
    required this.colors,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || colors.isEmpty) return;

    final corners = [Offset.zero, Offset(size.width, 0), Offset(0, size.height), Offset(size.width, size.height)];
    final maxRadius = corners.map((corner) => (corner - tapPosition).distance).reduce(math.max);
    final radius = maxRadius * Curves.easeOutCubic.transform(progress);
    final opacity = (1 - progress).clamp(0.0, 1.0);
    final rect = Rect.fromCircle(center: tapPosition, radius: radius);

    final gradientColors = [
      colors.first.withValues(alpha: 0.0),
      colors.first.withValues(alpha: 0.35 * opacity),
      colors.length > 1 ? colors[1].withValues(alpha: 0.45 * opacity) : colors.first.withValues(alpha: 0.45 * opacity),
      colors.last.withValues(alpha: 0.0),
    ];

    final paint = Paint()..shader = RadialGradient(colors: gradientColors, stops: const [0.55, 0.72, 0.88, 1.0],).createShader(rect);

    canvas.drawCircle(tapPosition, radius, paint);
  }

  @override
  bool shouldRepaint(covariant GradientRipplePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.tapPosition != tapPosition || oldDelegate.colors != colors;
  }
}
