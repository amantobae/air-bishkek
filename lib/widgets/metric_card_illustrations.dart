import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:bishkek_air/utils/aqi_utils.dart';
import 'package:bishkek_air/utils/weather_scene_utils.dart';

/// Иллюстрация погоды: день/ночь по времени + условия по коду WMO.
class WeatherSceneIllustration extends StatelessWidget {
  const WeatherSceneIllustration({
    super.key,
    required this.weatherCode,
    required this.isDay,
    this.isUiDark = true,
  });

  final int weatherCode;
  final bool isDay;
  final bool isUiDark;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _WeatherScenePainter(
        kind: WeatherSceneUtils.kindFromWmo(weatherCode),
        isDay: isDay,
        isUiDark: isUiDark,
      ),
      size: const Size(110, 100),
    );
  }
}

class _WeatherScenePainter extends CustomPainter {
  _WeatherScenePainter({
    required this.kind,
    required this.isDay,
    required this.isUiDark,
  });

  final WeatherSceneKind kind;
  final bool isDay;
  final bool isUiDark;

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _skyColors(),
        ).createShader(sky),
    );

    if (!isDay && kind != WeatherSceneKind.fog) _drawStars(canvas, size);

    if (WeatherSceneUtils.showSun(kind, isDay)) _drawSun(canvas, size);
    if (WeatherSceneUtils.showMoon(kind, isDay)) _drawMoon(canvas, size);

    if (WeatherSceneUtils.showClouds(kind)) {
      _drawClouds(canvas, size, dense: kind == WeatherSceneKind.overcast);
    }
    if (WeatherSceneUtils.showFog(kind)) _drawFog(canvas, size);

    if (WeatherSceneUtils.showRain(kind)) {
      _drawRain(
        canvas,
        size,
        heavy: kind == WeatherSceneKind.thunderstorm ||
            kind == WeatherSceneKind.rain,
      );
    }
    if (WeatherSceneUtils.showSnow(kind)) _drawSnow(canvas, size);

    if (kind == WeatherSceneKind.thunderstorm) _drawLightning(canvas, size);

    _drawMountains(canvas, size);
  }

  List<Color> _skyColors() {
    if (kind == WeatherSceneKind.fog) {
      return isDay
          ? const [Color(0xFFCBD5E1), Color(0xFFE2E8F0)]
          : const [Color(0xFF334155), Color(0xFF1E293B)];
    }
    if (kind == WeatherSceneKind.thunderstorm) {
      return const [Color(0xFF1E293B), Color(0xFF0F172A)];
    }
    if (WeatherSceneUtils.showRain(kind) || kind == WeatherSceneKind.drizzle) {
      return isDay
          ? const [Color(0xFF64748B), Color(0xFF94A3B8)]
          : const [Color(0xFF1E293B), Color(0xFF0F172A)];
    }
    if (kind == WeatherSceneKind.snow) {
      return isDay
          ? const [Color(0xFF94A3B8), Color(0xFFE2E8F0)]
          : const [Color(0xFF334155), Color(0xFF1E293B)];
    }
    if (!isDay) {
      return const [Color(0xFF1E1B4B), Color(0xFF0F172A)];
    }
    if (kind == WeatherSceneKind.overcast) {
      return const [Color(0xFF94A3B8), Color(0xFFCBD5E1)];
    }
    return const [Color(0xFF38BDF8), Color(0xFFE0F2FE)];
  }

  void _drawStars(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.8);
    const points = [
      Offset(14, 12),
      Offset(38, 20),
      Offset(62, 8),
      Offset(84, 24),
      Offset(50, 6),
      Offset(72, 16),
    ];
    for (final p in points) {
      canvas.drawCircle(p, 1.1, paint);
    }
  }

  void _drawMoon(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.62, size.height * 0.28);
    final skyCut = _skyColors().last;
    canvas.drawCircle(
      center,
      18,
      Paint()
        ..color = const Color(0xFFFFE082).withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawCircle(center, 13, Paint()..color = const Color(0xFFFFF59D));
    canvas.drawCircle(Offset(center.dx + 5, center.dy - 2), 11, Paint()..color = skyCut);
  }

  void _drawClouds(Canvas canvas, Size size, {bool dense = false}) {
    final opacity = isDay ? 0.55 : 0.28;
    final paint = Paint()..color = Colors.white.withOpacity(opacity);

    void puff(double cx, double cy, double w, double h) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy), width: w, height: h),
        paint,
      );
    }

    if (dense) {
      puff(size.width * 0.35, size.height * 0.28, 52, 20);
      puff(size.width * 0.55, size.height * 0.32, 48, 18);
      puff(size.width * 0.72, size.height * 0.26, 40, 16);
      puff(size.width * 0.48, size.height * 0.38, 44, 14);
    } else {
      puff(size.width * 0.48, size.height * 0.30, 46, 18);
      puff(size.width * 0.62, size.height * 0.34, 34, 14);
    }
  }

  void _drawFog(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(isDay ? 0.35 : 0.18);
    for (var i = 0; i < 4; i++) {
      final y = size.height * (0.22 + i * 0.08);
      canvas.drawRect(
        Rect.fromLTWH(0, y, size.width, size.height * 0.06),
        paint,
      );
    }
  }

  void _drawRain(Canvas canvas, Size size, {bool heavy = false}) {
    final paint = Paint()
      ..color = (isDay ? const Color(0xFF3B82F6) : const Color(0xFF93C5FD))
          .withOpacity(0.7)
      ..strokeWidth = heavy ? 1.4 : 1.1
      ..strokeCap = StrokeCap.round;
    final count = heavy ? 15 : 10;
    for (var i = 0; i < count; i++) {
      final x = 10.0 + i * (size.width - 20) / count;
      final y = 26.0 + (i % 3) * 9.0;
      canvas.drawLine(Offset(x, y), Offset(x - 4, y + 11), paint);
    }
  }

  void _drawSnow(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.85);
    for (var i = 0; i < 12; i++) {
      final x = 8.0 + i * 8.5;
      final y = 28.0 + (i % 4) * 8.0;
      canvas.drawCircle(Offset(x, y), 1.5, paint);
    }
  }

  void _drawSun(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.62, size.height * 0.28);
    canvas.drawCircle(
      center,
      20,
      Paint()
        ..color = const Color(0xFFFFD54F).withOpacity(0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawCircle(center, 14, Paint()..color = const Color(0xFFFFD54F));
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final inner = 18.0;
      final outer = 24.0;
      canvas.drawLine(
        Offset(center.dx + inner * math.cos(angle), center.dy + inner * math.sin(angle)),
        Offset(center.dx + outer * math.cos(angle), center.dy + outer * math.sin(angle)),
        Paint()
          ..color = const Color(0xFFFFD54F).withOpacity(0.75)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawLightning(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.58, 22)
      ..lineTo(size.width * 0.52, 38)
      ..lineTo(size.width * 0.60, 38)
      ..lineTo(size.width * 0.54, 52);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFFEB3B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _drawMountains(Canvas canvas, Size size) {
    final nightMountains = !isDay || isUiDark;
    final base = nightMountains ? const Color(0xFF0A1224) : const Color(0xFF64748B);
    final peak = nightMountains ? const Color(0xFF121C34) : const Color(0xFF94A3B8);
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.62)
      ..lineTo(size.width * 0.22, size.height * 0.48)
      ..lineTo(size.width * 0.42, size.height * 0.58)
      ..lineTo(size.width * 0.58, size.height * 0.42)
      ..lineTo(size.width * 0.78, size.height * 0.55)
      ..lineTo(size.width, size.height * 0.5)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = base);
    final path2 = Path()
      ..moveTo(size.width * 0.35, size.height)
      ..lineTo(size.width * 0.52, size.height * 0.52)
      ..lineTo(size.width * 0.72, size.height * 0.62)
      ..lineTo(size.width, size.height * 0.58)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path2, Paint()..color = peak);
  }

  @override
  bool shouldRepaint(covariant _WeatherScenePainter old) =>
      old.kind != kind || old.isDay != isDay || old.isUiDark != isUiDark;
}

/// Круговой индикатор влажности с «жидкостью».
class HumidityGaugeIllustration extends StatelessWidget {
  const HumidityGaugeIllustration({
    super.key,
    required this.percent,
    this.accent = const Color(0xFF64FFDA),
  });

  final double percent;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _HumidityGaugePainter(
        percent: percent.clamp(0, 100) / 100,
        accent: accent,
      ),
      size: const Size(110, 100),
    );
  }
}

class _HumidityGaugePainter extends CustomPainter {
  _HumidityGaugePainter({required this.percent, required this.accent});

  final double percent;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.55, size.height * 0.5);
    const radius = 34.0;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white.withOpacity(0.12),
    );

    final fillHeight = radius * 2 * percent;
    final fillRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy + radius - fillHeight / 2),
      width: radius * 2 - 4,
      height: fillHeight,
    );
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: radius - 2)));
    final liquidPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [Color(0xFF00897B), Color(0xFF4DB6AC)],
      ).createShader(fillRect);
    canvas.drawRect(fillRect, liquidPaint);

    final waveY = center.dy + radius - fillHeight;
    final wave = Path()
      ..moveTo(center.dx - radius, waveY)
      ..quadraticBezierTo(
        center.dx - radius * 0.3,
        waveY - 6,
        center.dx,
        waveY,
      )
      ..quadraticBezierTo(
        center.dx + radius * 0.35,
        waveY + 6,
        center.dx + radius,
        waveY,
      );
    canvas.drawPath(
      wave,
      Paint()
        ..color = const Color(0xFF80CBC4).withOpacity(0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.restore();

    final angle = math.pi * (1.15 - percent * 1.3);
    final dot = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    canvas.drawCircle(
      dot,
      5,
      Paint()
        ..color = accent
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(dot, 3.5, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(covariant _HumidityGaugePainter old) =>
      old.percent != percent || old.accent != accent;
}

/// Стилизованный ветер с листьями.
class WindSceneIllustration extends StatelessWidget {
  const WindSceneIllustration({
    super.key,
    required this.speedKmh,
    this.isUiDark = true,
  });

  final double speedKmh;
  final bool isUiDark;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _WindScenePainter(
        intensity: (speedKmh / 40).clamp(0.25, 1.0),
        isUiDark: isUiDark,
      ),
      size: const Size(110, 100),
    );
  }
}

class _WindScenePainter extends CustomPainter {
  _WindScenePainter({
    required this.intensity,
    required this.isUiDark,
  });

  final double intensity;
  final bool isUiDark;

  @override
  void paint(Canvas canvas, Size size) {
    final lineOpacity = 0.35 + intensity * 0.25;
    final lineColor = isUiDark
        ? Colors.white.withOpacity(lineOpacity)
        : const Color(0xFF475569).withOpacity(0.55 + intensity * 0.25);

    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = isUiDark ? 1.4 : 1.7
      ..strokeCap = StrokeCap.round;

    void curve(double y, double amp) {
      final path = Path()
        ..moveTo(size.width * 0.15, y)
        ..quadraticBezierTo(
          size.width * 0.45,
          y - amp,
          size.width * 0.85,
          y + amp * 0.4,
        );
      canvas.drawPath(path, paint);
    }

    curve(size.height * 0.35, 10 * intensity);
    curve(size.height * 0.52, 8 * intensity);
    if (intensity > 0.45) curve(size.height * 0.68, 12 * intensity);

    final leafPaint = Paint()..color = const Color(0xFF8D6E63).withOpacity(0.85);
    final leaves = [
      Offset(size.width * 0.55, size.height * 0.38),
      Offset(size.width * 0.72, size.height * 0.55),
      if (intensity > 0.5) Offset(size.width * 0.42, size.height * 0.62),
    ];
    for (final p in leaves) {
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(-0.35);
      canvas.drawOval(const Rect.fromLTWH(-5, -3, 10, 6), leafPaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _WindScenePainter old) =>
      old.intensity != intensity || old.isUiDark != isUiDark;
}

/// Кольцевой индикатор AQI для карточки PM2.5.
class AqiRingIllustration extends StatelessWidget {
  const AqiRingIllustration({
    super.key,
    required this.aqi,
    required this.textPrimary,
    required this.textTertiary,
  });

  final int aqi;
  final Color textPrimary;
  final Color textTertiary;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _AqiRingPainter(
        aqi: aqi,
        color: AqiUtils.colorForAqi(aqi),
        textPrimary: textPrimary,
        textTertiary: textTertiary,
      ),
      size: const Size(110, 100),
    );
  }
}

class _AqiRingPainter extends CustomPainter {
  _AqiRingPainter({
    required this.aqi,
    required this.color,
    required this.textPrimary,
    required this.textTertiary,
  });

  final int aqi;
  final Color color;
  final Color textPrimary;
  final Color textTertiary;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.55, size.height * 0.5);
    const radius = 34.0;
    const stroke = 5.0;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = Colors.white.withOpacity(0.1),
    );

    final sweep = (aqi.clamp(0, 300) / 300) * math.pi * 1.65;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi * 0.75,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color,
    );

    final tp = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$aqi',
            style: TextStyle(
              color: textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(
            text: '\nAQI',
            style: TextStyle(
              color: textTertiary,
              fontSize: 10,
              height: 1.1,
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      center - Offset(tp.width / 2, tp.height / 2 - 2),
    );
  }

  @override
  bool shouldRepaint(covariant _AqiRingPainter old) =>
      old.aqi != aqi ||
      old.color != color ||
      old.textPrimary != textPrimary ||
      old.textTertiary != textTertiary;
}
