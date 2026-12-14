import 'package:material_ui/material_ui.dart';

class GradientCircleBorderPainter extends CustomPainter {
  final Gradient gradient;
  final double strokeWidth;

  const GradientCircleBorderPainter({
    required this.gradient,
    this.strokeWidth = 1,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()..shader = gradient.createShader(rect)..style = PaintingStyle.stroke..strokeWidth = strokeWidth;

    canvas.drawCircle(Offset(size.width / 2, size.height / 2), (size.width - strokeWidth) / 2, paint);
  }

  @override
  bool shouldRepaint(covariant GradientCircleBorderPainter oldDelegate) {
    return oldDelegate.gradient != gradient || oldDelegate.strokeWidth != strokeWidth;
  }
}
