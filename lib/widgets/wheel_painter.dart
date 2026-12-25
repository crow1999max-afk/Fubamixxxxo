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

  // Vibrant base colors for segment gradients
  static const List<List<Color>> segmentGradients = [
    [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
    [Color(0xFF22D3EE), Color(0xFF0891B2)],
    [Color(0xFFF43F5E), Color(0xFFBE123C)],
    [Color(0xFF10B981), Color(0xFF047857)],
    [Color(0xFFF59E0B), Color(0xFFB45309)],
    [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
    [Color(0xFFEC4899), Color(0xFFBE185D)],
    [Color(0xFF14B8A6), Color(0xFF0F766E)],
    [Color(0xFFF97316), Color(0xFFC2410C)],
    [Color(0xFF6366F1), Color(0xFF4338CA)],
    [Color(0xFF84CC16), Color(0xFF4D7C0F)],
    [Color(0xFFA855F7), Color(0xFF7E22CE)],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (options.isEmpty) {
      _drawEmptyWheel(canvas, size);
      return;
    }

    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 6;
    final segmentAngle = 2 * pi / options.length;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(currentAngle);

    for (int i = 0; i < options.length; i++) {
      final startAngle = i * segmentAngle - pi / 2;
      final sweepAngle = segmentAngle;
      final colors = segmentGradients[i % segmentGradients.length];

      // Draw segment with gradient
      final rect = Rect.fromCircle(center: Offset.zero, radius: radius);
      final gradient = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + sweepAngle,
        colors: [colors[0], colors[1], colors[0]],
        stops: const [0.0, 0.5, 1.0],
      );

      final paint = Paint()
        ..shader = gradient.createShader(rect)
        ..style = PaintingStyle.fill;

      canvas.drawArc(rect, startAngle, sweepAngle, true, paint);

      // Draw segment border with glow
      final borderPaint = Paint()
        ..color = const Color(0xFF0B1020).withOpacity(0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);

      canvas.drawArc(rect, startAngle, sweepAngle, true, borderPaint);

      // Draw text
      _drawSegmentText(canvas, options[i].name, startAngle, sweepAngle, radius);
    }

    canvas.restore();

    // Draw outer glow ring
    final outerGlow = Paint()
      ..color = const Color(0xFF8B5CF6).withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, radius, outerGlow);

    // Draw outer ring
    final outerPaint = Paint()
      ..color = const Color(0xFF8B5CF6).withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius + 2, outerPaint);

    // Draw tick marks around the edge
    for (int i = 0; i < options.length; i++) {
      final angle = i * segmentAngle - pi / 2 + currentAngle;
      final innerX = center.dx + (radius - 10) * cos(angle);
      final innerY = center.dy + (radius - 10) * sin(angle);
      final outerX = center.dx + (radius + 8) * cos(angle);
      final outerY = center.dy + (radius + 8) * sin(angle);

      final tickPaint = Paint()
        ..color = const Color(0xFF22D3EE).withOpacity(0.8)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(innerX, innerY), Offset(outerX, outerY), tickPaint);
    }

    // Draw center circle with gradient
    final centerGradient = RadialGradient(
      colors: [
        const Color(0xFF1E293B),
        const Color(0xFF0B1020),
      ],
    );
    final centerPaint = Paint()
      ..shader = centerGradient.createShader(
        Rect.fromCircle(center: center, radius: 32),
      )
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 32, centerPaint);

    // Center border
    final centerBorderPaint = Paint()
      ..color = const Color(0xFF8B5CF6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, 32, centerBorderPaint);

    // Center icon
    final textPainter = TextPainter(
      text: const TextSpan(
        text: '🎡',
        style: TextStyle(fontSize: 28),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2,
          center.dy - textPainter.height / 2),
    );
  }

  void _drawSegmentText(
    Canvas canvas,
    String text,
    double startAngle,
    double sweepAngle,
    double radius,
  ) {
    final midAngle = startAngle + sweepAngle / 2;
    final textRadius = radius * 0.62;

    final x = textRadius * cos(midAngle);
    final y = textRadius * sin(midAngle);

    canvas.save();
    canvas.translate(x, y);
    // Rotate so text reads from center outward (RTL friendly)
    canvas.rotate(midAngle + pi / 2);

    // Smart truncation based on segment size
    String displayText = text;
    final segmentDegrees = sweepAngle * 180 / pi;
    int maxChars;
    if (segmentDegrees < 20) {
      maxChars = 4;
    } else if (segmentDegrees < 30) {
      maxChars = 6;
    } else if (segmentDegrees < 45) {
      maxChars = 10;
    } else {
      maxChars = 14;
    }

    if (displayText.length > maxChars) {
      displayText = '${displayText.substring(0, maxChars - 1)}…';
    }

    final fontSize = segmentDegrees < 20
        ? 10.0
        : (segmentDegrees < 30 ? 12.0 : (segmentDegrees < 45 ? 14.0 : 16.0));

    final textPainter = TextPainter(
      text: TextSpan(
        text: displayText,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          fontFamily: 'Cairo',
          shadows: const [
            Shadow(color: Color(0x99000000), blurRadius: 3, offset: Offset(1, 1)),
          ],
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );

    textPainter.layout(maxWidth: radius * 0.55);
    textPainter.paint(
      canvas,
      Offset(-textPainter.width / 2, -textPainter.height / 2),
    );

    canvas.restore();
  }

  void _drawEmptyWheel(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 6;

    // Dashed circle effect
    final paint = Paint()
      ..color = const Color(0xFF151C30)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, paint);

    // Inner glow
    final innerGlow = Paint()
      ..color = const Color(0xFF8B5CF6).withOpacity(0.08)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawCircle(center, radius * 0.7, innerGlow);

    final borderPaint = Paint()
      ..color = const Color(0xFF8B5CF6).withOpacity(0.4)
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
          fontFamily: 'Cairo',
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

/// A custom painted triangle pointer that sits above the wheel
class PointerPainter extends CustomPainter {
  final Color color;
  final double size;

  PointerPainter({this.color = const Color(0xFF22D3EE), this.size = 28});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    final path = Path();
    final w = size.width;
    final h = size.height;

    // Draw a sharp triangle pointing down
    path.moveTo(w / 2, h); // bottom tip
    path.lineTo(w * 0.15, 0); // top left
    path.lineTo(w * 0.85, 0); // top right
    path.close();

    canvas.drawPath(path, paint);

    // Inner highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    final highlightPath = Path();
    highlightPath.moveTo(w / 2, h * 0.7);
    highlightPath.lineTo(w * 0.35, h * 0.15);
    highlightPath.lineTo(w * 0.5, h * 0.15);
    highlightPath.close();

    canvas.drawPath(highlightPath, highlightPaint);
  }

  @override
  bool shouldRepaint(covariant PointerPainter oldDelegate) => false;
}
