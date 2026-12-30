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
    final inactivePaint = Paint()..color = color..strokeWidth = 2.5..strokeCap = StrokeCap.round;
    final activePaint = Paint()..color = activeColor..strokeWidth = 2.5..strokeCap = StrokeCap.round;
    final markerPaint = Paint()..color = markerColor;

    const markerRadius = 7.0;
    const dotRadius = 1.4;
    const horizontalPadding = 2.0;
    const silenceThreshold = 0.005;
    const maxDisplayAmplitude = 0.15;

    final minX = markerRadius;
    final maxX = size.width - markerRadius;
    final barCount = amplitudes.length;

    if (barCount == 0 || maxX <= minX) return;

    final waveformWidth = maxX - minX - horizontalPadding * 2;
    final spacing = barCount > 1 ? waveformWidth / (barCount - 1) : 0.0;

    for (int i = 0; i < barCount; i++) {
      final x = minX + horizontalPadding + i * spacing;
      final amplitude = amplitudes[i].abs().clamp(0.0, 1.0);
      final isActive = barCount == 1 ? progress > 0 : i / (barCount - 1) <= progress;
      final paint = isActive ? activePaint : inactivePaint;

      if (amplitude < silenceThreshold) {
        canvas.drawCircle(Offset(x, centerY), dotRadius, paint);

        continue;
      }

      final normalizedAmplitude = (amplitude / maxDisplayAmplitude).clamp(0.0, 1.0);
      final barHeight = 3.0 + normalizedAmplitude * (size.height - 6.0);

      canvas.drawLine(Offset(x, centerY - barHeight / 2), Offset(x, centerY + barHeight / 2), paint);
    }

    final markerX = minX + (maxX - minX) * progress.clamp(0.0, 1.0);

    canvas.drawCircle(Offset(markerX, centerY), markerRadius, markerPaint);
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
