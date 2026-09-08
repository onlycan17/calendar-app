import 'dart:math' as math;
import 'package:flutter/material.dart';

class AmbientSunsetFieldBackdrop extends StatefulWidget {
  const AmbientSunsetFieldBackdrop({super.key});

  @override
  State<AmbientSunsetFieldBackdrop> createState() =>
      _AmbientSunsetFieldBackdropState();
}

class _AmbientSunsetFieldBackdropState extends State<AmbientSunsetFieldBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, Widget? _) {
            return CustomPaint(
              painter: _SunsetFieldPainter(progress: _controller.value),
              child: const SizedBox.expand(),
            );
          },
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.0, -0.3),
              radius: 1.2,
              colors: <Color>[
                Colors.orange.withValues(alpha: 0.1),
                Colors.purple.withValues(alpha: 0.05),
                Colors.black.withValues(alpha: 0.2),
              ],
              stops: const <double>[0.0, 0.6, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}

class _SunsetFieldPainter extends CustomPainter {
  const _SunsetFieldPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    _drawPaintedSky(canvas, size);
    _drawSun(canvas, size);
    _drawClouds(canvas, size);
    _drawDistantTreeLine(canvas, size);
    _drawHills(canvas, size);
    _drawField(canvas, size);
    _drawFloatingLight(canvas, size);
    _drawVignette(canvas, size);
  }

  void _drawPaintedSky(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Color(0xFF42579B),
          Color(0xFF8E6BB5),
          Color(0xFFF08E75),
          Color(0xFFFFD68D),
          Color(0xFF7EA566),
        ],
        stops: <double>[0, 0.24, 0.5, 0.68, 1],
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    final Paint washPaint = Paint()
      ..strokeWidth = size.height * 0.04
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 12; i += 1) {
      final double y = size.height * (0.08 + i * 0.046);
      final double wave = math.sin(progress * math.pi * 2 + i * 0.7) * 8;
      final Path path = Path()
        ..moveTo(-40, y + wave)
        ..cubicTo(
          size.width * 0.28,
          y - 20 - wave,
          size.width * 0.62,
          y + 26 + wave,
          size.width + 40,
          y - 6,
        );
      washPaint.color = Color.lerp(
        const Color(0xFFFFF2C7).withValues(alpha: 0.16),
        const Color(0xFF6A5EA8).withValues(alpha: 0.1),
        i / 11,
      )!;
      canvas.drawPath(path, washPaint);
    }
  }

  void _drawSun(Canvas canvas, Size size) {
    final double drift = math.sin(progress * math.pi * 2) * size.width * 0.012;
    final Offset center = Offset(size.width * 0.72 + drift, size.height * 0.34);
    final double radius = size.shortestSide * 0.145;
    final Paint glowPaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          const Color(0xFFFFF4B8).withValues(alpha: 0.78),
          const Color(0xFFFFB66D).withValues(alpha: 0.28),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 3.6));
    canvas.drawCircle(center, radius * 3.6, glowPaint);
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFFFFDF82));
    canvas.drawCircle(
      center.translate(-radius * 0.28, -radius * 0.18),
      radius * 0.36,
      Paint()..color = const Color(0xFFFFF3B2).withValues(alpha: 0.38),
    );
  }

  void _drawClouds(Canvas canvas, Size size) {
    for (int i = 0; i < 5; i += 1) {
      final double baseX =
          ((progress * (0.22 + i * 0.035) + i * 0.23) % 1.0) *
              (size.width + 260) -
          150;
      final double y = size.height * (0.12 + i * 0.06);
      final double scale = 0.72 + i * 0.1;
      final Path cloudPath = Path()
        ..moveTo(baseX - 32 * scale, y + 18 * scale)
        ..cubicTo(
          baseX - 6 * scale,
          y - 20 * scale,
          baseX + 38 * scale,
          y - 24 * scale,
          baseX + 66 * scale,
          y + 8 * scale,
        )
        ..cubicTo(
          baseX + 102 * scale,
          y - 16 * scale,
          baseX + 150 * scale,
          y + 3 * scale,
          baseX + 168 * scale,
          y + 28 * scale,
        )
        ..cubicTo(
          baseX + 104 * scale,
          y + 38 * scale,
          baseX + 34 * scale,
          y + 42 * scale,
          baseX - 32 * scale,
          y + 18 * scale,
        )
        ..close();
      canvas.drawPath(
        cloudPath,
        Paint()..color = Colors.white.withValues(alpha: 0.18 - i * 0.012),
      );
      canvas.drawPath(
        cloudPath.shift(Offset(0, 6 * scale)),
        Paint()..color = const Color(0xFFFFC59A).withValues(alpha: 0.08),
      );
    }
  }

  void _drawDistantTreeLine(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = const Color(0xFF456B51).withValues(alpha: 0.7);
    final double baseY = size.height * 0.61;
    for (int i = 0; i < 28; i += 1) {
      final double x = i * size.width / 27;
      final double height = size.height * (0.035 + (i % 5) * 0.008);
      final Path path = Path()
        ..moveTo(x - 18, baseY + 16)
        ..quadraticBezierTo(x, baseY - height, x + 18, baseY + 16)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  void _drawHills(Canvas canvas, Size size) {
    final Path farHill = Path()
      ..moveTo(0, size.height * 0.65)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.5,
        size.width * 0.58,
        size.height * 0.63,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.72,
        size.width,
        size.height * 0.58,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(farHill, Paint()..color = const Color(0xFF6D935D));
    canvas.drawPath(
      farHill.shift(const Offset(0, 8)),
      Paint()..color = const Color(0xFFFFC772).withValues(alpha: 0.08),
    );

    final Path nearHill = Path()
      ..moveTo(0, size.height * 0.76)
      ..quadraticBezierTo(
        size.width * 0.24,
        size.height * 0.62,
        size.width * 0.54,
        size.height * 0.73,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.84,
        size.width,
        size.height * 0.7,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(nearHill, Paint()..color = const Color(0xFF3F7444));
  }

  void _drawField(Canvas canvas, Size size) {
    final Paint basePaint = Paint()
      ..shader =
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color(0xFF7AA348),
              Color(0xFF426F35),
              Color(0xFF183822),
            ],
            stops: <double>[0, 0.48, 1],
          ).createShader(
            Rect.fromLTWH(
              0,
              size.height * 0.68,
              size.width,
              size.height * 0.32,
            ),
          );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.68, size.width, size.height * 0.32),
      basePaint,
    );

    final Paint bladePaint = Paint()
      ..color = const Color(0xFFE4D773).withValues(alpha: 0.5)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    final Paint shadowPaint = Paint()
      ..color = const Color(0xFF1A3925).withValues(alpha: 0.38)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    const int rows = 11;
    for (int row = 0; row < rows; row += 1) {
      final double y = size.height * (0.7 + row * 0.029);
      final double step = 14.0 + row * 2.5;
      final double sway =
          math.sin(progress * math.pi * 2 + row * 0.55) * (4 + row);
      for (double x = -20.0; x < size.width + 20; x += step) {
        final Offset tip = Offset(x + sway, y - 16 - row * 1.9);
        final Offset root = Offset(x, y + row * 6);
        canvas.drawLine(root.translate(2, 3), tip.translate(2, 3), shadowPaint);
        canvas.drawLine(root, tip, bladePaint);
      }
    }

    final Paint pathPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          const Color(0xFFFFD98E).withValues(alpha: 0.2),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    final Path path = Path()
      ..moveTo(size.width * 0.46, size.height)
      ..cubicTo(
        size.width * 0.49,
        size.height * 0.88,
        size.width * 0.54,
        size.height * 0.78,
        size.width * 0.59,
        size.height * 0.68,
      )
      ..cubicTo(
        size.width * 0.53,
        size.height * 0.77,
        size.width * 0.48,
        size.height * 0.88,
        size.width * 0.38,
        size.height,
      )
      ..close();
    canvas.drawPath(path, pathPaint);
  }

  void _drawFloatingLight(Canvas canvas, Size size) {
    for (int i = 0; i < 34; i += 1) {
      final double phase = progress * math.pi * 2 + i * 1.33;
      final double x = (i * 67 % size.width) + math.sin(phase) * 22;
      final double y =
          size.height * (0.48 + (i % 8) * 0.055) + math.cos(phase) * 12;
      final double radius = 0.8 + math.sin(phase).abs() * 1.6;
      final Paint paint = Paint()
        ..shader =
            RadialGradient(
              colors: <Color>[
                const Color(0xFFFFF8B8).withValues(alpha: 0.62),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromCircle(center: Offset(x, y), radius: radius * 5),
            );
      canvas.drawCircle(Offset(x, y), radius * 5, paint);
      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()..color = const Color(0xFFFFF7B0).withValues(alpha: 0.55),
      );
    }
  }

  void _drawVignette(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint paint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.08, -0.12),
        radius: 1.2,
        colors: <Color>[
          Colors.transparent,
          const Color(0xFF2B2240).withValues(alpha: 0.22),
          Colors.black.withValues(alpha: 0.35),
        ],
        stops: const <double>[0, 0.72, 1],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(_SunsetFieldPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
