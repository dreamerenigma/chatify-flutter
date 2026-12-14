import 'package:material_ui/material_ui.dart';

class GradientRoundedBorderPainter extends CustomPainter {
  final Gradient gradient;
  final double strokeWidth;
  final double borderRadius;

  const GradientRoundedBorderPainter({
    required this.gradient,
    this.strokeWidth = 1,
    this.borderRadius = 12,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()..shader = gradient.createShader(rect)..style = PaintingStyle.stroke..strokeWidth = strokeWidth;
    final rrect = RRect.fromRectAndRadius(rect.deflate(strokeWidth / 2), Radius.circular(borderRadius));

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant GradientRoundedBorderPainter oldDelegate) {
    return oldDelegate.gradient != gradient || oldDelegate.strokeWidth != strokeWidth || oldDelegate.borderRadius != borderRadius;
  }
}
