import 'package:flutter/material.dart';

import 'theme.dart';

/// The BaseComms logo: a white "b" shaped like a chat bubble,
/// on a rounded square in the brand gradient.
///
/// This draws the same artwork as assets/app-icons/basecomms-combined.svg,
/// the source of the app icon.
class BaseCommsLogo extends StatelessWidget {
  const BaseCommsLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: const _BaseCommsLogoPainter()));
  }
}

class _BaseCommsLogoPainter extends CustomPainter {
  const _BaseCommsLogoPainter();

  /// The side of the square the artwork is specified in,
  /// matching the SVG's view box.
  static const _artworkSize = 256.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.shortestSide / _artworkSize);

    const bounds = Rect.fromLTWH(0, 0, _artworkSize, _artworkSize);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bounds, const Radius.circular(58)),
      Paint()..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xff2450e0),
          kBaseCommsBrandColor,
          kBaseCommsBrandColorSecondary,
        ]).createShader(bounds));

    final letter = Path()
      ..addRRect(RRect.fromRectAndRadius(
          const Rect.fromLTWH(66, 48, 34, 160), const Radius.circular(17)))
      ..addOval(Rect.fromCircle(center: const Offset(134, 152), radius: 56))
      ..addRect(const Rect.fromLTWH(83, 176, 51, 32));
    final dots = Path();
    for (final x in const [110.0, 134.0, 158.0]) {
      dots.addOval(Rect.fromCircle(center: Offset(x, 152), radius: 9));
    }
    canvas.drawPath(
      Path.combine(PathOperation.difference, letter, dots),
      Paint()..color = Colors.white);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_BaseCommsLogoPainter oldDelegate) => false;
}
