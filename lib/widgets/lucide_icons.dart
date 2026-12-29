import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Lucide icons used across all Hadirku mobile screens,
/// rendered directly from Lucide 24x24 stroke geometry.
enum HadirkuIconType {
  home,
  history,
  fileText,
  listChecks,
  circleUserRound,
  mapPin,
  logIn,
  logOut,
  timer,
  calendar,
  paperclip,
  check,
  x,
  chevronDown,
  chevronLeft,
  chevronRight,
  search,
  plus,
  smartphone,
  keyRound,
  circleExclamation,
  refreshCw,
  circleCheck,
  arrowUp,
  clock,
  eye,
  eyeOff,
}

class HadirkuIcon extends StatelessWidget {
  const HadirkuIcon(
    this.type, {
    super.key,
    required this.color,
    this.size = 24,
    this.strokeWidth = 2.0,
  });

  final HadirkuIconType type;
  final Color color;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        size: Size.square(size),
        painter: _LucideIconPainter(
          type: type,
          color: color,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _LucideIconPainter extends CustomPainter {
  _LucideIconPainter({
    required this.type,
    required this.color,
    required this.strokeWidth,
  });

  final HadirkuIconType type;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width, size.height) / 24.0;
    final dx = (size.width - 24.0 * scale) / 2.0;
    final dy = (size.height - 24.0 * scale) / 2.0;
    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale, scale);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (type) {
      case HadirkuIconType.home:
        final house = Path()
          ..moveTo(3, 10)
          ..lineTo(12, 3)
          ..lineTo(21, 10)
          ..lineTo(21, 19)
          ..arcToPoint(const Offset(19, 21), radius: const Radius.circular(2))
          ..lineTo(5, 21)
          ..arcToPoint(const Offset(3, 19), radius: const Radius.circular(2))
          ..close();
        final door = Path()
          ..moveTo(9, 21)
          ..lineTo(9, 12)
          ..lineTo(15, 12)
          ..lineTo(15, 21);
        canvas.drawPath(house, paint);
        canvas.drawPath(door, paint);

      case HadirkuIconType.history:
        final arc = Path()
          ..moveTo(3, 12)
          ..arcToPoint(
            const Offset(12, 3),
            radius: const Radius.circular(9),
            clockwise: true,
          )
          ..arcToPoint(
            const Offset(21, 12),
            radius: const Radius.circular(9),
            clockwise: true,
          )
          ..arcToPoint(
            const Offset(12, 21),
            radius: const Radius.circular(9),
            clockwise: true,
          )
          ..arcToPoint(
            const Offset(5.3, 18.3),
            radius: const Radius.circular(9),
            clockwise: true,
          );
        final arrow = Path()
          ..moveTo(3, 7)
          ..lineTo(3, 12)
          ..lineTo(8, 12);
        final hands = Path()
          ..moveTo(12, 7)
          ..lineTo(12, 12)
          ..lineTo(16, 14);
        canvas.drawPath(arc, paint);
        canvas.drawPath(arrow, paint);
        canvas.drawPath(hands, paint);

      case HadirkuIconType.fileText:
        final doc = Path()
          ..moveTo(15, 2)
          ..lineTo(6, 2)
          ..arcToPoint(
            const Offset(4, 4),
            radius: const Radius.circular(2),
            clockwise: false,
          )
          ..lineTo(4, 20)
          ..arcToPoint(
            const Offset(6, 22),
            radius: const Radius.circular(2),
            clockwise: false,
          )
          ..lineTo(18, 22)
          ..arcToPoint(
            const Offset(20, 20),
            radius: const Radius.circular(2),
            clockwise: false,
          )
          ..lineTo(20, 7)
          ..close();
        final fold = Path()
          ..moveTo(14, 2)
          ..lineTo(14, 8)
          ..lineTo(20, 8);
        final lines = Path()
          ..moveTo(8, 13)
          ..lineTo(16, 13)
          ..moveTo(8, 17)
          ..lineTo(16, 17)
          ..moveTo(8, 9)
          ..lineTo(10, 9);
        canvas.drawPath(doc, paint);
        canvas.drawPath(fold, paint);
        canvas.drawPath(lines, paint);

      case HadirkuIconType.listChecks:
        final p = Path()
          ..moveTo(3, 17)
          ..lineTo(5, 19)
          ..lineTo(9, 15)
          ..moveTo(3, 7)
          ..lineTo(5, 9)
          ..lineTo(9, 5)
          ..moveTo(13, 6)
          ..lineTo(21, 6)
          ..moveTo(13, 12)
          ..lineTo(21, 12)
          ..moveTo(13, 18)
          ..lineTo(21, 18);
        canvas.drawPath(p, paint);

      case HadirkuIconType.circleUserRound:
        canvas.drawCircle(const Offset(12, 12), 10, paint);
        canvas.drawCircle(const Offset(12, 10), 3, paint);
        final shoulders = Path()
          ..moveTo(7, 20.66)
          ..quadraticBezierTo(7.5, 16.5, 12, 16.5)
          ..quadraticBezierTo(16.5, 16.5, 17, 20.66);
        canvas.drawPath(shoulders, paint);

      case HadirkuIconType.mapPin:
        final pin = Path()
          ..moveTo(20, 10)
          ..cubicTo(20, 14.99, 14.46, 20.19, 12.6, 21.8)
          ..arcToPoint(
            const Offset(11.4, 21.8),
            radius: const Radius.circular(1),
          )
          ..cubicTo(9.54, 20.19, 4, 14.99, 4, 10)
          ..arcToPoint(const Offset(20, 10), radius: const Radius.circular(8));
        canvas.drawPath(pin, paint);
        canvas.drawCircle(const Offset(12, 10), 3, paint);

      case HadirkuIconType.logIn:
        final arrow = Path()
          ..moveTo(15, 3)
          ..lineTo(19, 3)
          ..arcToPoint(const Offset(21, 5), radius: const Radius.circular(2))
          ..lineTo(21, 19)
          ..arcToPoint(const Offset(19, 21), radius: const Radius.circular(2))
          ..lineTo(15, 21)
          ..moveTo(10, 17)
          ..lineTo(15, 12)
          ..lineTo(10, 7)
          ..moveTo(15, 12)
          ..lineTo(3, 12);
        canvas.drawPath(arrow, paint);

      case HadirkuIconType.logOut:
        final arrow = Path()
          ..moveTo(9, 21)
          ..lineTo(5, 21)
          ..arcToPoint(const Offset(3, 19), radius: const Radius.circular(2))
          ..lineTo(3, 5)
          ..arcToPoint(const Offset(5, 3), radius: const Radius.circular(2))
          ..lineTo(9, 3)
          ..moveTo(16, 17)
          ..lineTo(21, 12)
          ..lineTo(16, 7)
          ..moveTo(21, 12)
          ..lineTo(9, 12);
        canvas.drawPath(arrow, paint);

      case HadirkuIconType.timer:
        final top = Path()
          ..moveTo(10, 2)
          ..lineTo(14, 2)
          ..moveTo(12, 14)
          ..lineTo(15, 11);
        canvas.drawPath(top, paint);
        canvas.drawCircle(const Offset(12, 14), 8, paint);

      case HadirkuIconType.calendar:
        canvas.drawLine(const Offset(8, 2), const Offset(8, 6), paint);
        canvas.drawLine(const Offset(16, 2), const Offset(16, 6), paint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 4, 18, 18),
            const Radius.circular(2),
          ),
          paint,
        );
        canvas.drawLine(const Offset(3, 10), const Offset(21, 10), paint);

      case HadirkuIconType.paperclip:
        final clip = Path()
          ..moveTo(13.234, 20.252)
          ..lineTo(21, 12.3)
          ..arcToPoint(
            const Offset(13.8, 5.1),
            radius: const Radius.circular(5.1),
            clockwise: false,
          )
          ..lineTo(4.7, 14.3)
          ..arcToPoint(
            const Offset(9.2, 18.8),
            radius: const Radius.circular(3.2),
            clockwise: false,
          )
          ..lineTo(17.1, 10.9)
          ..arcToPoint(
            const Offset(15.2, 9.0),
            radius: const Radius.circular(1.35),
            clockwise: false,
          )
          ..lineTo(8.5, 15.7);
        canvas.drawPath(clip, paint);

      case HadirkuIconType.check:
        final p = Path()
          ..moveTo(20, 6)
          ..lineTo(9, 17)
          ..lineTo(4, 12);
        canvas.drawPath(p, paint);

      case HadirkuIconType.x:
        canvas.drawLine(const Offset(18, 6), const Offset(6, 18), paint);
        canvas.drawLine(const Offset(6, 6), const Offset(18, 18), paint);

      case HadirkuIconType.chevronDown:
        final p = Path()
          ..moveTo(6, 9)
          ..lineTo(12, 15)
          ..lineTo(18, 9);
        canvas.drawPath(p, paint);

      case HadirkuIconType.chevronLeft:
        final p = Path()
          ..moveTo(15, 18)
          ..lineTo(9, 12)
          ..lineTo(15, 6);
        canvas.drawPath(p, paint);

      case HadirkuIconType.chevronRight:
        final p = Path()
          ..moveTo(9, 18)
          ..lineTo(15, 12)
          ..lineTo(9, 6);
        canvas.drawPath(p, paint);

      case HadirkuIconType.search:
        canvas.drawCircle(const Offset(11, 11), 8, paint);
        canvas.drawLine(const Offset(21, 21), const Offset(16.65, 16.65), paint);

      case HadirkuIconType.plus:
        canvas.drawLine(const Offset(5, 12), const Offset(19, 12), paint);
        canvas.drawLine(const Offset(12, 5), const Offset(12, 19), paint);

      case HadirkuIconType.smartphone:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(5, 2, 14, 20),
            const Radius.circular(2),
          ),
          paint,
        );
        canvas.drawLine(const Offset(12, 18), const Offset(12.01, 18), paint);

      case HadirkuIconType.keyRound:
        canvas.drawCircle(const Offset(7.5, 15.5), 5.5, paint);
        final stem = Path()
          ..moveTo(11.4, 11.6)
          ..lineTo(20.5, 2.5)
          ..moveTo(17.5, 5.5)
          ..lineTo(20, 8)
          ..moveTo(14.5, 8.5)
          ..lineTo(17, 11);
        canvas.drawPath(stem, paint);

      case HadirkuIconType.circleExclamation:
        canvas.drawCircle(const Offset(12, 12), 10, paint);
        canvas.drawLine(const Offset(12, 8), const Offset(12, 12), paint);
        canvas.drawLine(const Offset(12, 16), const Offset(12.01, 16), paint);

      case HadirkuIconType.refreshCw:
        final topArc = Path()
          ..moveTo(3, 12)
          ..arcToPoint(
            const Offset(19.5, 6.5),
            radius: const Radius.circular(9),
            clockwise: true,
          )
          ..lineTo(21, 8);
        final topHead = Path()
          ..moveTo(21, 3)
          ..lineTo(21, 8)
          ..lineTo(16, 8);
        final botArc = Path()
          ..moveTo(21, 12)
          ..arcToPoint(
            const Offset(4.5, 17.5),
            radius: const Radius.circular(9),
            clockwise: true,
          )
          ..lineTo(3, 16);
        final botHead = Path()
          ..moveTo(8, 16)
          ..lineTo(3, 16)
          ..lineTo(3, 21);
        canvas.drawPath(topArc, paint);
        canvas.drawPath(topHead, paint);
        canvas.drawPath(botArc, paint);
        canvas.drawPath(botHead, paint);

      case HadirkuIconType.circleCheck:
        canvas.drawCircle(const Offset(12, 12), 10, paint);
        final check = Path()
          ..moveTo(9, 12)
          ..lineTo(11, 14)
          ..lineTo(15, 10);
        canvas.drawPath(check, paint);

      case HadirkuIconType.arrowUp:
        final arrow = Path()
          ..moveTo(5, 12)
          ..lineTo(12, 5)
          ..lineTo(19, 12)
          ..moveTo(12, 19)
          ..lineTo(12, 5);
        canvas.drawPath(arrow, paint);

      case HadirkuIconType.clock:
        canvas.drawCircle(const Offset(12, 12), 10, paint);
        final hands = Path()
          ..moveTo(12, 6)
          ..lineTo(12, 12)
          ..lineTo(16, 14);
        canvas.drawPath(hands, paint);

      case HadirkuIconType.eye:
        final outline = Path()
          ..moveTo(2, 12)
          ..cubicTo(4.5, 7, 8, 5, 12, 5)
          ..cubicTo(16, 5, 19.5, 7, 22, 12)
          ..cubicTo(19.5, 17, 16, 19, 12, 19)
          ..cubicTo(8, 19, 4.5, 17, 2, 12)
          ..close();
        canvas.drawPath(outline, paint);
        canvas.drawCircle(const Offset(12, 12), 3, paint);

      case HadirkuIconType.eyeOff:
        final upper = Path()
          ..moveTo(9.88, 5.24)
          ..cubicTo(10.57, 5.08, 11.28, 5, 12, 5)
          ..cubicTo(16, 5, 19.5, 7, 22, 12)
          ..cubicTo(21.1, 13.7, 20.0, 15.1, 18.7, 16.1);
        final lower = Path()
          ..moveTo(14.12, 18.76)
          ..cubicTo(13.43, 18.92, 12.72, 19, 12, 19)
          ..cubicTo(8, 19, 4.5, 17, 2, 12)
          ..cubicTo(3.2, 9.7, 4.7, 8.0, 6.4, 6.8);
        final pupil = Path()
          ..moveTo(10.7, 9.3)
          ..arcToPoint(
            const Offset(14.7, 13.3),
            radius: const Radius.circular(3),
            clockwise: true,
          );
        canvas.drawPath(upper, paint);
        canvas.drawPath(lower, paint);
        canvas.drawPath(pupil, paint);
        canvas.drawLine(const Offset(3, 3), const Offset(21, 21), paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LucideIconPainter oldDelegate) {
    return oldDelegate.type != type ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
