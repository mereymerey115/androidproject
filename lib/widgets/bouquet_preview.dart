import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../models/flower.dart';

const paperColors = {
  'Pink': Color(0xFFEFC3D3),
  'Green': Color(0xFFBCCEA8),
  'Yellow': Color(0xFFF5E2A4),
  'Cream': Color(0xFFEADBC5),
};

const ribbonColors = {
  'Green': Color(0xFF79966B),
  'Pink': Color(0xFFCF8FA8),
  'Gold': Color(0xFFD7B759),
};

class BouquetPreview extends StatelessWidget {
  final List<Flower> flowers;
  final Map<String, int> selection;
  final String paper;
  final String ribbon;
  final String card;

  const BouquetPreview({
    super.key,
    required this.flowers,
    required this.selection,
    required this.paper,
    required this.ribbon,
    required this.card,
  });

  @override
  Widget build(BuildContext context) {
    final blooms = flowers
        .expand(
          (f) => List.filled(
        selection[f.id] ?? 0,
        f,
      ),
    )
        .take(35)
        .toList();

    return AspectRatio(
      aspectRatio: 1.1,

      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFFFF2F6),
              Color(0xFFE7EEDB),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
        ),

        child: blooms.isEmpty
            ? const Center(
          child: Text(
            'Choose your first flower ❀',
            style: TextStyle(
              color: Color(0xFF567649),
            ),
          ),
        )
            : TweenAnimationBuilder<double>(
          key: ValueKey(
            '${selection.toString()}$paper$ribbon$card',
          ),

          tween: Tween<double>(
            begin: .94,
            end: 1,
          ),

          duration: const Duration(
            milliseconds: 350,
          ),

          curve: Curves.easeOut,

          builder: (_, value, __) {
            return Transform.scale(
              scale: value,

              child: CustomPaint(
                painter: BouquetPainter(
                  blooms,
                  paperColors[paper]!,
                  ribbonColors[ribbon]!,
                  card,
                ),
                child: const SizedBox.expand(),
              ),
            );
          },
        ),
      ),
    );
  }
}

class BouquetPainter extends CustomPainter {
  final List<Flower> flowers;
  final Color paper;
  final Color ribbon;
  final String card;

  BouquetPainter(
      this.flowers,
      this.paper,
      this.ribbon,
      this.card,
      );

  Paint p(Color color) {
    return Paint()
      ..color = color
      ..isAntiAlias = true;
  }

  void shape(
      Canvas canvas,
      List<Offset> points,
      Color color,
      ) {
    final path = Path()
      ..addPolygon(points, true);

    canvas.drawPath(path, p(color));
  }

  @override
  void paint(Canvas c, Size size) {
    c.save();

    final s = math.min(
      size.width / 360,
      size.height / 340,
    );

    c.translate(
      (size.width - 360 * s) / 2,
      (size.height - 340 * s) / 2,
    );

    c.scale(s);

    final points = List.generate(
      flowers.length,
          (i) {
        final angle = i * 2.399963;

        final radius = math.sqrt(i) *
            math.min(
              23.0,
              108 /
                  math.sqrt(
                    math.max(
                      1,
                      flowers.length - 1,
                    ),
                  ),
            );

        return Offset(
          180 + math.cos(angle) * radius,
          112 + math.sin(angle) * radius * .68,
        );
      },
    );

    c.drawOval(
      const Rect.fromLTWH(
        110, 302, 140, 15,
      ),
      p(const Color(0x22000000)),
    );

    for (final point in points) {
      c.drawLine(
        const Offset(180, 299),
        point,
        p(const Color(0xFF658951))
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }

    for (var i = 0; i < 9; i++) {
      c.save();

      c.translate(
        90 + i * 22.0,
        150 + (i * 17) % 40.0,
      );

      c.rotate((i - 4) * .22);

      c.drawOval(
        const Rect.fromLTWH(
          -9, -30, 18, 60,
        ),
        p(
          i.isEven
              ? const Color(0xFF7FA56E)
              : const Color(0xFFA3BF86),
        ),
      );

      c.restore();
    }

    shape(
      c,
      [
        const Offset(37, 128),
        const Offset(180, 179),
        const Offset(323, 128),
        const Offset(215, 300),
        const Offset(145, 300),
      ],
      paper,
    );

    shape(
      c,
      [
        const Offset(37, 128),
        const Offset(180, 179),
        const Offset(145, 300),
      ],
      Colors.white.withValues(alpha: .32),
    );

    shape(
      c,
      [
        const Offset(323, 128),
        const Offset(180, 179),
        const Offset(215, 300),
      ],
      Colors.black.withValues(alpha: .055),
    );

    for (var i = 0; i < flowers.length; i++) {
      drawFlower(
        c,
        points[i],
        flowers[i].id,
        flowers.length > 22
            ? .72
            : flowers.length > 12
            ? .85
            : 1.0,
      );
    }

    final bow = Path()
      ..moveTo(180, 258)
      ..cubicTo(
        97, 202, 107, 285, 180, 258,
      )
      ..cubicTo(
        253, 202, 263, 285, 180, 258,
      )
      ..close();

    c.drawPath(bow, p(ribbon));

    shape(
      c,
      [
        const Offset(176, 255),
        const Offset(149, 294),
        const Offset(169, 287),
        const Offset(181, 264),
        const Offset(199, 294),
        const Offset(210, 289),
        const Offset(185, 255),
      ],
      ribbon,
    );

    c.drawCircle(
      const Offset(180, 258),
      8,
      p(ribbon),
    );

    if (card != 'None') {
      c.save();

      c.translate(230, 199);
      c.rotate(.17);

      c.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(
            0, 0, 77, 49,
          ),
          const Radius.circular(5),
        ),
        p(const Color(0xFFFFFCF3)),
      );

      final tp = TextPainter(
        text: TextSpan(
          text: card == 'With Love'
              ? '♡'
              : card == 'Happy Birthday'
              ? '✧'
              : '❀',

          style: const TextStyle(
            fontSize: 22,
            color: Color(0xFFA67586),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tp.paint(
        c,
        Offset((77 - tp.width) / 2, 2),
      );

      tp.dispose();

      c.drawLine(
        const Offset(13, 34),
        const Offset(64, 34),
        p(const Color(0xFFD8B9C2))
          ..strokeWidth = 1.5,
      );

      c.restore();
    }

    c.restore();
  }

  void drawFlower(
      Canvas c,
      Offset point,
      String id,
      double scale,
      ) {
    c.save();

    c.translate(point.dx, point.dy);
    c.scale(scale);

    final color = <String, Color>{
      'rose': const Color(0xFFE599B4),
      'peony': const Color(0xFFF4B9D0),
      'tulip': const Color(0xFFF5D77D),
      'daisy': const Color(0xFFFFFDF5),
      'lavender': const Color(0xFFAE91CF),
      'sunflower': const Color(0xFFF4C54B),
      'lily': const Color(0xFFFFE6E8),
      'orchid': const Color(0xFFCE9ACB),
    }[id] ??
        Colors.pink;

    if (id == 'tulip') {
      final path = Path()
        ..moveTo(-17, -15)
        ..quadraticBezierTo(-22, 20, 0, 20)
        ..quadraticBezierTo(22, 20, 17, -15)
        ..lineTo(6, -7)
        ..lineTo(0, -20)
        ..lineTo(-7, -7)
        ..close();

      c.drawPath(path, p(color));
    } else if (id == 'lavender') {
      for (var j = 0; j < 6; j++) {
        c.drawOval(
          Rect.fromCenter(
            center: Offset(
              j.isEven ? -5 : 5,
              -24 + j * 8.0,
            ),
            width: 15,
            height: 12,
          ),
          p(color),
        );
      }
    } else {
      final n =
      id == 'daisy' || id == 'sunflower'
          ? 10
          : 6;

      for (var j = 0; j < n; j++) {
        c.save();

        c.rotate(j * 2 * math.pi / n);

        c.drawOval(
          Rect.fromCenter(
            center: const Offset(0, -13),
            width: n == 10 ? 12 : 24,
            height: 32,
          ),
          p(color),
        );

        c.restore();
      }

      c.drawCircle(
        Offset.zero,
        10,
        p(
          id == 'sunflower'
              ? const Color(0xFF80552D)
              : id == 'daisy'
              ? const Color(0xFFEBC153)
              : color,
        ),
      );

      if (id == 'rose' || id == 'peony') {
        final path = Path()
          ..moveTo(-8, 0)
          ..quadraticBezierTo(-7, -12, 6, -7)
          ..quadraticBezierTo(14, 4, 0, 8)
          ..quadraticBezierTo(-8, 7, -3, -2);

        c.drawPath(
          path,
          p(const Color(0xFFB66E8C))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }

    c.restore();
  }

  @override
  bool shouldRepaint(
      covariant BouquetPainter oldDelegate,
      ) {
    return true;
  }
}