import 'dart:math';
import 'package:flutter/material.dart';
import '../models/wheel_option.dart';

class WheelPainter extends CustomPainter {
  final List<WheelOption> options;
  final double currentAngle;
  final int? winningIndex;
  final bool isSpinning;

  WheelPainter({
    required this.options,
    required this.currentAngle,
    this.winningIndex,
    this.isSpinning = false,
  });

  // Vibrant colors for segments
  static const List<Color> segmentColors = [
    Color(0xFF8B5CF6), // Purple
    Color(0xFF22D3EE), // Cyan
    Color(0xFFF43F5E), // Rose
    Color(0xFF10B981), // Emerald
    Color(0xFFF59E0B), // Amber
    Color(0xFF3B82F6), // Blue
    Color(0xFFEC4899), // Pink
    Color(0xFF14B8A6), // Teal
    Color(0xFFF97316), // Orange
    Color(0xFF6366F1), // Indigo
    Color(0xFF84CC16), // Lime
    Color(0xFFA855F7), // Violet
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (options.isEmpty) {
      _drawEmptyWheel(canvas, size);
      return;
    }

    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 4;
    final segmentAngle = 2 * pi / options.length;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(currentAngle);

    for (int i = 0; i < options.length; i++) {
      final startAngle = i * segmentAngle - pi / 2;
      final sweepAngle = segmentAngle;

      // Draw segment
      final paint = Paint()
        ..color = segmentColors[i % segmentColors.length]
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );

      // Draw segment border
      final borderPaint = Paint()
        ..color = const Color(0xFF0B1020)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: radius),
        startAngle,
        sweepAngle,
        true,
        borderPaint,
      );

      // Draw text
      _drawSegmentText(
        canvas,
        options[i].name,
        startAngle,
        sweepAngle,
        radius,
      );
    }

    canvas.restore();

    // Draw center circle
    final centerPaint = Paint()
      ..color = const Color(0xFF0B1020)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 28, centerPaint);

    final centerBorderPaint = Paint()
      ..color = const Color(0xFF8B5CF6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, 28, centerBorderPaint);

    // Draw center icon
    final textPainter = TextPainter(
      text: const TextSpan(
        text: '🎡',
        style: TextStyle(fontSize: 24),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2,
          center.dy - textPainter.height / 2),
    );

    // Draw outer ring
    final outerPaint = Paint()
      ..color = const Color(0xFF8B5CF6).withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius + 2, outerPaint);

    // Draw tick marks around the edge
    for (int i = 0; i < options.length; i++) {
      final angle = i * segmentAngle - pi / 2 + currentAngle;
      final innerX = center.dx + (radius - 8) * cos(angle);
      final innerY = center.dy + (radius - 8) * sin(angle);
      final outerX = center.dx + (radius + 6) * cos(angle);
      final outerY = center.dy + (radius + 6) * sin(angle);

      final tickPaint = Paint()
        ..color = const Color(0xFF22D3EE)
        ..strokeWidth = 2;
      canvas.drawLine(Offset(innerX, innerY), Offset(outerX, outerY), tickPaint);
    }
  }

  void _drawSegmentText(
    Canvas canvas,
    String text,
    double startAngle,
    double sweepAngle,
    double radius,
  ) {
    final midAngle = startAngle + sweepAngle / 2;
    final textRadius = radius * 0.65;

    final x = textRadius * cos(midAngle);
    final y = textRadius * sin(midAngle);

    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(midAngle + pi / 2);

    // Truncate long text
    String displayText = text;
    final maxChars = options.length > 8 ? 6 : (options.length > 4 ? 10 : 14);
    if (displayText.length > maxChars) {
      displayText = '${displayText.substring(0, maxChars - 1)}…';
    }

    final fontSize = options.length > 8
        ? 11.0
        : (options.length > 4 ? 14.0 : 16.0);

    final textPainter = TextPainter(
      text: TextSpan(
        text: displayText,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          shadows: const [
            Shadow(color: Colors.black54, blurRadius: 2),
          ],
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );

    textPainter.layout(maxWidth: radius * 0.5);
    textPainter.paint(
      canvas,
      Offset(-textPainter.width / 2, -textPainter.height / 2),
    );

    canvas.restore();
  }

  void _drawEmptyWheel(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 4;

    final paint = Paint()
      ..color = const Color(0xFF151C30)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, paint);

    final borderPaint = Paint()
      ..color = const Color(0xFF8B5CF6).withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius, borderPaint);

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'أضف خيارات\nللبدء',
        style: TextStyle(
          color: Color(0xFF94A3B8),
          fontSize: 18,
          height: 1.5,
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2,
          center.dy - textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant WheelPainter oldDelegate) {
    return oldDelegate.currentAngle != currentAngle ||
        oldDelegate.options != options ||
        oldDelegate.winningIndex != winningIndex ||
        oldDelegate.isSpinning != isSpinning;
  }
}