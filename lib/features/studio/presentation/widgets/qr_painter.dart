import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:qr/qr.dart';
import '../../../../core/theme/brand.dart';
import '../../domain/design.dart';

class QrPainter extends CustomPainter {
  const QrPainter(this.matrix, this.design, {this.photo});
  final QrImage matrix;
  final Design design;
  final ui.Image? photo;

  // Keep a four-module quiet zone on screen and in every export.
  static const border = 4;
  @override
  void paint(Canvas canvas, Size size) {
    final count = matrix.moduleCount;
    final unit = size.shortestSide / (count + 2 * border);
    canvas.drawRect(Offset.zero & size, Paint()..color = design.paper);
    canvas.save();
    canvas.scale(unit);
    canvas.translate(border.toDouble(), border.toDouble());
    final area = Offset.zero & Size.square(count.toDouble());
    if (design.hasBackdrop && photo != null) {
      paintImage(
        canvas: canvas,
        rect: area,
        image: photo!,
        fit: BoxFit.cover,
        opacity: design.opacity,
        filterQuality: FilterQuality.high,
      );
    }
    final brush = Paint()..color = design.ink;
    if (design.gradient) {
      brush.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [design.ink, design.end],
      ).createShader(area);
    }
    final inset = design.gap / 2;
    final shape = design.shape;
    bool dark(int x, int y) =>
        x >= 0 && x < count && y >= 0 && y < count && matrix.isDark(y, x);
    final horizontal =
        shape == ModuleShape.fluid || shape == ModuleShape.horizontal;
    final vertical =
        shape == ModuleShape.fluid || shape == ModuleShape.vertical;
    final square = Paint()
      ..color = brush.color
      ..shader = brush.shader
      ..isAntiAlias = false;
    final radius = Radius.circular(.5 - inset);
    final diamond = Path()
      ..moveTo(.5, 0)
      ..lineTo(1, .5)
      ..lineTo(.5, 1)
      ..lineTo(0, .5)
      ..close();
    final gem = Paint()
      ..color = brush.color
      ..shader = brush.shader
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = .23 - design.gap;
    for (int y = 0; y < count; y++) {
      for (int x = 0; x < count; x++) {
        if ((y < 7 && (x < 7 || x >= count - 7)) || (x < 7 && y >= count - 7)) {
          continue;
        }
        if (!dark(x, y)) continue;
        final cell = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
        final rect = cell.deflate(inset);
        switch (shape) {
          case ModuleShape.square:
            canvas.drawRect(rect, design.gap == 0 ? square : brush);
          case ModuleShape.dot:
            canvas.drawOval(rect, brush);
          case ModuleShape.diamond:
            final path = diamond.shift(cell.topLeft);
            canvas.drawPath(path, brush);
            canvas.drawPath(path, gem);
          case ModuleShape.fluid:
          case ModuleShape.vertical:
          case ModuleShape.horizontal:
            final l = horizontal && dark(x - 1, y);
            final r = horizontal && dark(x + 1, y);
            final t = vertical && dark(x, y - 1);
            final b = vertical && dark(x, y + 1);
            // Slight overlaps eliminate pinholes between adjoining modules.
            canvas.drawRRect(
              RRect.fromLTRBAndCorners(
                l ? cell.left - .09 : rect.left,
                t ? cell.top - .09 : rect.top,
                r ? cell.right + .09 : rect.right,
                b ? cell.bottom + .09 : rect.bottom,
                topLeft: l || t ? Radius.zero : radius,
                topRight: r || t ? Radius.zero : radius,
                bottomLeft: l || b ? Radius.zero : radius,
                bottomRight: r || b ? Radius.zero : radius,
              ),
              brush,
            );
        }
      }
    }
    for (final origin in [
      Offset.zero,
      Offset(count - 7, 0),
      Offset(0, count - 7),
    ]) {
      final outer = origin & const Size.square(7);
      canvas.drawDRRect(
        eyeRect(outer, design.eye),
        eyeRect(outer.deflate(1), design.eye, 1),
        brush,
      );
      canvas.drawRRect(eyeRect(outer.deflate(2), design.eye, 2), brush);
    }
    if (design.hasLogo) {
      final logo = Rect.fromCenter(
        center: area.center,
        width: count * design.size,
        height: count * design.size,
      );
      final radius = logo.width * design.roundness;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          logo.inflate(.62),
          Radius.circular(radius + .62),
        ),
        Paint()..color = design.paper,
      );
      canvas.save();
      canvas.clipRRect(RRect.fromRectAndRadius(logo, Radius.circular(radius)));
      if (design.art == Artwork.image && photo != null) {
        paintImage(
          canvas: canvas,
          rect: logo,
          image: photo!,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.high,
        );
      } else {
        canvas.translate(logo.left, logo.top);
        ArtworkPainter(design.art, design.ink).paint(canvas, logo.size);
      }
      canvas.restore();
    }
    canvas.restore();
  }

  static RRect eyeRect(Rect rect, EyeShape shape, [double depth = 0]) {
    final radius = switch (shape) {
      EyeShape.square => 0.0,
      EyeShape.circle => rect.shortestSide / 2,
      EyeShape.leaf => (2.85 - depth),
      EyeShape.rounded => math.max(.85, 2.25 - depth),
    };
    final r = Radius.circular(radius);
    final alt = shape == EyeShape.leaf ? Radius.zero : r;
    return RRect.fromRectAndCorners(
      rect,
      topLeft: r,
      topRight: alt,
      bottomLeft: alt,
      bottomRight: r,
    );
  }

  Future<Uint8List> png() async {
    final width = matrix.moduleCount + 2 * border;
    final pixels = width * (1536 / width).ceil();
    final recorder = ui.PictureRecorder();
    paint(Canvas(recorder), Size.square(pixels.toDouble()));
    final picture = recorder.endRecording();
    try {
      final image = await picture.toImage(pixels, pixels);
      try {
        final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      } finally {
        image.dispose();
      }
    } finally {
      picture.dispose();
    }
  }

  @override
  bool shouldRepaint(QrPainter oldDelegate) =>
      matrix != oldDelegate.matrix ||
      design != oldDelegate.design ||
      photo != oldDelegate.photo;
}

class ArtworkPainter extends CustomPainter {
  const ArtworkPainter(this.art, this.color);
  final Artwork art;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (art == Artwork.mark) {
      const BrandPainter().paint(canvas, size);
      return;
    }
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final path = Path();
    switch (art) {
      case Artwork.heart:
        path
          ..moveTo(50, 91)
          ..cubicTo(40, 81, 4, 57, 4, 32)
          ..cubicTo(4, 6, 34, 0, 50, 22)
          ..cubicTo(66, 0, 96, 6, 96, 32)
          ..cubicTo(96, 57, 60, 81, 50, 91)
          ..close();
      case Artwork.star:
        for (int i = 0; i < 10; i++) {
          final radius = i.isEven ? 49.0 : 24.0;
          final point =
              Offset.fromDirection(math.pi * (i / 5 - .5), radius) +
              const Offset(50, 53);
          if (i == 0) {
            path.moveTo(point.dx, point.dy);
          } else {
            path.lineTo(point.dx, point.dy);
          }
        }
        path.close();
      case Artwork.bolt:
        path
          ..moveTo(60, 2)
          ..lineTo(14, 58)
          ..lineTo(44, 58)
          ..lineTo(37, 98)
          ..lineTo(88, 39)
          ..lineTo(56, 39)
          ..close();
      default:
        break;
    }
    canvas.drawPath(path, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(ArtworkPainter oldDelegate) =>
      art != oldDelegate.art || color != oldDelegate.color;
}
