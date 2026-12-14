import 'package:material_ui/material_ui.dart';

class VoiceWaveformPainter extends CustomPainter {
  final double progress;
  final List<double> amplitudes;
  final Color color;
  final Color activeColor;
  final Color markerColor;

  const VoiceWaveformPainter({
    required this.progress,
    required this.amplitudes,
    required this.color,
    required this.activeColor,
    required this.markerColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (amplitudes.isEmpty) return;

    final centerY = size.height / 2;

    final inactivePaint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final markerPaint = Paint()..color = markerColor;

    const markerRadius = 7.0;
    const dotRadius = 1.4;
    const horizontalPadding = 2.0;

    final minX = markerRadius;
    final maxX = size.width - markerRadius;
    final barCount = amplitudes.length;

    if (barCount == 0 || maxX <= minX) return;

    // Используем всю доступную ширину waveform.
    final waveformWidth = maxX - minX - horizontalPadding * 2;

    final spacing = barCount > 1
        ? waveformWidth / (barCount - 1)
        : 0.0;

    final maxAmplitude = amplitudes.fold<double>(
      0.0,
          (maxValue, value) => value > maxValue ? value : maxValue,
    );

    for (int i = 0; i < barCount; i++) {
      final x = minX + horizontalPadding + i * spacing;
      final amplitude = amplitudes[i].clamp(0.0, 1.0);

      final normalizedAmplitude = maxAmplitude > 0
          ? (amplitude / maxAmplitude).clamp(0.0, 1.0)
          : 0.0;

      final isActive = barCount == 1
          ? progress > 0
          : i / (barCount - 1) <= progress;

      final paint = isActive ? activePaint : inactivePaint;

      if (normalizedAmplitude < 0.12) {
        // Маленькие точки с видимым расстоянием между ними.
        canvas.drawCircle(
          Offset(x, centerY),
          dotRadius,
          paint,
        );
      } else {
        // Немного более широкие вертикальные полоски.
        final barHeight = 3.0 +
            normalizedAmplitude * (size.height - 6.0);

        canvas.drawLine(Offset(x, centerY - barHeight / 2), Offset(x, centerY + barHeight / 2),
          paint,
        );
      }
    }

    final markerX = minX +
        (maxX - minX) * progress.clamp(0.0, 1.0);

    canvas.drawCircle(
      Offset(markerX, centerY),
      markerRadius,
      markerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant VoiceWaveformPainter oldDelegate) {
    return oldDelegate.progress != progress ||
      oldDelegate.amplitudes != amplitudes ||
      oldDelegate.color != color ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.markerColor != markerColor;
  }
}
