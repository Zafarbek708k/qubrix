import 'package:flutter/material.dart';

class BrandPainter extends CustomPainter {
  const BrandPainter({this.fullBleed = false});
  final bool fullBleed;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    const tile = Rect.fromLTWH(0, 0, 100, 100);
    final bg = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xff9976ff), Color(0xff6641f2), Color(0xff4220ba)],
      ).createShader(tile);
    canvas.drawRRect(
      RRect.fromRectAndRadius(tile, Radius.circular(fullBleed ? 0 : 27)),
      bg,
    );
    final white = Paint()..color = Colors.white;
    for (final origin in const [
      Offset(18, 18),
      Offset(54, 18),
      Offset(18, 54),
    ]) {
      final outer = origin & const Size.square(28);
      canvas.drawDRRect(
        RRect.fromRectAndRadius(outer, const Radius.circular(9)),
        RRect.fromRectAndRadius(outer.deflate(8.5), const Radius.circular(3)),
        white,
      );
    }
    canvas.drawRRect(
      RRect.fromLTRBR(54, 54, 65, 65, const Radius.circular(4)),
      white,
    );
    canvas.drawPath(
      Path()
        ..moveTo(77, 59)
        ..lineTo(77, 77)
        ..lineTo(59, 77),
      white
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 10,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(BrandPainter oldDelegate) =>
      fullBleed != oldDelegate.fullBleed;
}
