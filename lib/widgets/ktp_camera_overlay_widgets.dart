import 'package:flutter/material.dart';

class KtpCornerIndicator extends StatelessWidget {
  const KtpCornerIndicator({
    super.key,
    required this.isTop,
    required this.isLeft,
    required this.color,
    this.top,
    this.bottom,
    this.left,
    this.right,
  });

  final bool isTop;
  final bool isLeft;
  final Color color;
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          border: Border(
            top: isTop ? BorderSide(color: color, width: 3) : BorderSide.none,
            bottom:
                !isTop ? BorderSide(color: color, width: 3) : BorderSide.none,
            left: isLeft ? BorderSide(color: color, width: 3) : BorderSide.none,
            right:
                !isLeft ? BorderSide(color: color, width: 3) : BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class FrameOverlayPainter extends CustomPainter {
  FrameOverlayPainter({required this.frameSize, required this.framePosition});

  final Size frameSize;
  final Offset framePosition;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withValues(alpha: 0.5);

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, framePosition.dy), paint);

    canvas.drawRect(
      Rect.fromLTWH(
        0,
        framePosition.dy + frameSize.height,
        size.width,
        size.height - (framePosition.dy + frameSize.height),
      ),
      paint,
    );

    canvas.drawRect(
      Rect.fromLTWH(0, framePosition.dy, framePosition.dx, frameSize.height),
      paint,
    );

    canvas.drawRect(
      Rect.fromLTWH(
        framePosition.dx + frameSize.width,
        framePosition.dy,
        size.width - (framePosition.dx + frameSize.width),
        frameSize.height,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(FrameOverlayPainter oldDelegate) {
    return oldDelegate.frameSize != frameSize ||
        oldDelegate.framePosition != framePosition;
  }
}

class GridOverlayPainter extends CustomPainter {
  GridOverlayPainter({required this.frameColor});

  final Color frameColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..strokeWidth = 1;

    final centerPaint = Paint()
      ..color = frameColor.withValues(alpha: 0.3)
      ..strokeWidth = 2;

    final dx = size.width / 3;
    final dy = size.height / 3;

    for (var i = 1; i < 3; i++) {
      final x = dx * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    for (var i = 1; i < 3; i++) {
      final y = dy * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    const crosshairSize = 30.0;

    canvas.drawLine(
      Offset(centerX - crosshairSize, centerY),
      Offset(centerX + crosshairSize, centerY),
      centerPaint,
    );

    canvas.drawLine(
      Offset(centerX, centerY - crosshairSize),
      Offset(centerX, centerY + crosshairSize),
      centerPaint,
    );

    canvas.drawCircle(Offset(centerX, centerY), 8, centerPaint);
  }

  @override
  bool shouldRepaint(GridOverlayPainter oldDelegate) => true;
}
