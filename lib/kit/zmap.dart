import 'dart:math' as math;
import 'dart:ui' show PathMetric;
import 'package:flutter/material.dart';
import 'kit.dart';

/// Drawn city map (no map SDK needed) — Developed by Israr
class CityMap {
  static const w = 400.0, h = 520.0;
  static const rest = Offset(72, 118);
  static const home = Offset(322, 420);
  static const riderStart = Offset(250, 40);

  static Path route() => Path()
    ..moveTo(72, 118)
    ..lineTo(150, 118)
    ..quadraticBezierTo(170, 118, 170, 138)
    ..lineTo(170, 296)
    ..quadraticBezierTo(170, 316, 190, 316)
    ..lineTo(302, 316)
    ..quadraticBezierTo(322, 316, 322, 336)
    ..lineTo(322, 420);

  /// rider coming to the restaurant (rider app pickup leg)
  static Path pickup() => Path()
    ..moveTo(250, 40)
    ..lineTo(250, 98)
    ..quadraticBezierTo(250, 118, 230, 118)
    ..lineTo(72, 118);

  static final List<Path> loops = [
    Path()
      ..moveTo(-10, 118)
      ..lineTo(410, 118),
    Path()
      ..moveTo(170, -10)
      ..lineTo(170, 530),
    Path()
      ..moveTo(410, 316)
      ..lineTo(-10, 316),
    Path()
      ..moveTo(322, 530)
      ..lineTo(322, -10),
    Path()
      ..moveTo(-10, 228)
      ..lineTo(170, 228)
      ..lineTo(170, 316)
      ..lineTo(410, 316),
    Path()
      ..moveTo(250, -10)
      ..lineTo(250, 316)
      ..lineTo(-10, 316),
  ];
}

class MapPainter extends CustomPainter {
  final double progress;
  final bool showRoute;
  final double dash;
  final Path? path;
  final Color routeColor;
  MapPainter({this.progress = 0, this.showRoute = false, this.dash = 0, this.path, this.routeColor = Z.green});

  void label(Canvas c, String t, Offset at, {double angle = 0}) {
    final tp = TextPainter(
      text: TextSpan(text: t, style: const TextStyle(color: Color(0xFF9DAA98), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: .8)),
      textDirection: TextDirection.ltr,
    )..layout();
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(angle);
    tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / CityMap.w, size.height / CityMap.h);
    canvas.drawRect(const Rect.fromLTWH(0, 0, CityMap.w, CityMap.h), Paint()..color = const Color(0xFFEFF3E8));

    // river
    final river = Path()
      ..moveTo(-10, 470)
      ..cubicTo(80, 440, 130, 510, 230, 490)
      ..cubicTo(310, 474, 340, 505, 410, 488);
    canvas.drawPath(river, Paint()
      ..color = const Color(0xFFCDE7F2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26);

    final block = Paint()..color = const Color(0xFFE4EADC);
    final roof = Paint()..color = const Color(0xFFDCE3D2);
    final park = Paint()..color = const Color(0xFFD3EBC6);
    for (final b in const [
      Rect.fromLTWH(12, 14, 144, 90), Rect.fromLTWH(184, 14, 52, 90), Rect.fromLTWH(264, 14, 44, 90), Rect.fromLTWH(336, 14, 72, 90),
      Rect.fromLTWH(12, 132, 144, 82), Rect.fromLTWH(184, 132, 52, 170), Rect.fromLTWH(264, 132, 44, 170), Rect.fromLTWH(336, 132, 72, 170),
      Rect.fromLTWH(12, 330, 144, 120), Rect.fromLTWH(184, 330, 124, 120),
    ]) {
      canvas.drawRRect(RRect.fromRectAndRadius(b, const Radius.circular(10)), block);
      canvas.drawRRect(RRect.fromRectAndRadius(b.deflate(10), const Radius.circular(6)), roof);
    }
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(12, 242, 144, 60), const Radius.circular(12)), park);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(336, 330, 72, 120), const Radius.circular(12)), park);
    final tree = Paint()..color = const Color(0xFFB7DDA2);
    final tree2 = Paint()..color = const Color(0xFFA5D28C);
    for (final t in const [Offset(30, 258), Offset(58, 284), Offset(92, 262), Offset(126, 286), Offset(352, 350), Offset(388, 372), Offset(356, 410), Offset(390, 430)]) {
      canvas.drawCircle(t, 9, tree);
      canvas.drawCircle(t + const Offset(-2, -2), 5, tree2);
    }

    final road = Paint()
      ..color = Colors.white
      ..strokeCap = StrokeCap.round;
    void line(Offset a, Offset b, double wd) => canvas.drawLine(a, b, road..strokeWidth = wd);
    line(const Offset(-10, 118), const Offset(410, 118), 22);
    line(const Offset(-10, 316), const Offset(410, 316), 24);
    line(const Offset(170, -10), const Offset(170, 530), 22);
    line(const Offset(322, -10), const Offset(322, 530), 20);
    line(const Offset(-10, 228), const Offset(170, 228), 9);
    line(const Offset(250, -10), const Offset(250, 316), 9);
    line(const Offset(90, 316), const Offset(90, 460), 9);
    final mid = Paint()
      ..color = const Color(0xFFFFE9A6)
      ..strokeWidth = 1.6;
    for (double x = 0; x < CityMap.w; x += 16) {
      canvas.drawLine(Offset(x, 316), Offset(x + 8, 316), mid);
    }
    for (double y = 0; y < CityMap.h; y += 16) {
      canvas.drawLine(Offset(170, y), Offset(170, y + 8), mid);
    }
    label(canvas, 'GREEN AVENUE', const Offset(86, 330));
    label(canvas, 'MAIN BLVD', const Offset(183, 60), angle: math.pi / 2);
    label(canvas, 'PARK STREET', const Offset(335, 230), angle: math.pi / 2);
    label(canvas, 'RIVERSIDE', const Offset(250, 482));
    label(canvas, 'CENTRAL PARK', const Offset(84, 272));

    final p = path;
    if (showRoute && p != null) {
      final m = p.computeMetrics().first;
      final at = m.length * progress;
      canvas.drawPath(p, Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round);
      canvas.drawPath(m.extractPath(0, at), Paint()
        ..color = const Color(0xFFBFC9BC)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round);
      final rest = Paint()
        ..color = routeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round;
      for (double d = at + dash * 18; d < m.length; d += 18) {
        canvas.drawPath(m.extractPath(d, math.min(d + 10, m.length)), rest);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant MapPainter old) => old.progress != progress || old.dash != dash || old.showRoute != showRoute;
}

class _Ping extends StatelessWidget {
  final double t;
  final Color color;
  final double size;
  const _Ping({required this.t, required this.color, required this.size});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: Container(
          width: size * (.3 + .7 * t),
          height: size * (.3 + .7 * t),
          decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: .35 * (1 - t))),
        ),
      ),
    );
  }
}

/// Live map with route, pins and a top-down scooter that turns with the road
class LiveMap extends StatefulWidget {
  final double progress;
  final bool riding;
  final Path? path;
  final Offset from;
  final Offset to;
  final String fromPin;
  final String toPin;
  const LiveMap({super.key, required this.progress, this.riding = true, this.path, this.from = CityMap.rest, this.to = CityMap.home, this.fromPin = Img.pinRest, this.toPin = Img.pinHome});
  @override
  State<LiveMap> createState() => _LiveMapState();
}

class _LiveMapState extends State<LiveMap> with SingleTickerProviderStateMixin {
  late final AnimationController pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
  late Path path = widget.path ?? CityMap.route();
  late PathMetric metric = path.computeMetrics().first;

  @override
  void didUpdateWidget(covariant LiveMap old) {
    super.didUpdateWidget(old);
    if (old.path != widget.path) {
      path = widget.path ?? CityMap.route();
      metric = path.computeMetrics().first;
    }
  }

  @override
  void dispose() {
    pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (_, box) {
      final sx = box.maxWidth / CityMap.w, sy = box.maxHeight / CityMap.h;
      Offset map(Offset o) => Offset(o.dx * sx, o.dy * sy);
      final tan = metric.getTangentForOffset(metric.length * widget.progress.clamp(0.0, 1.0).toDouble());
      final pos = map(tan?.position ?? widget.from);
      final v = tan?.vector ?? const Offset(1, 0);
      final heading = math.atan2(v.dy * sy, v.dx * sx) + math.pi / 2;
      return AnimatedBuilder(
        animation: pulse,
        builder: (_, __) {
          final a = map(widget.from), b = map(widget.to);
          return Stack(clipBehavior: Clip.hardEdge, children: [
            Positioned.fill(child: CustomPaint(painter: MapPainter(progress: widget.progress, showRoute: true, dash: 1 - pulse.value, path: path))),
            Positioned(left: b.dx - 32, top: b.dy - 32, child: _Ping(t: pulse.value, color: Z.yellowDeep, size: 64)),
            Positioned(left: b.dx - 22, top: b.dy - 52, child: Image.asset(widget.toPin, width: 44, height: 56)),
            if (!widget.riding) Positioned(left: a.dx - 34, top: a.dy - 34, child: _Ping(t: pulse.value, color: Z.green, size: 68)),
            Positioned(left: a.dx - 22, top: a.dy - 52, child: Image.asset(widget.fromPin, width: 44, height: 56)),
            if (widget.riding) ...[
              Positioned(left: pos.dx - 30, top: pos.dy - 30, child: _Ping(t: pulse.value, color: Z.green, size: 60)),
              Positioned(
                left: pos.dx - 32,
                top: pos.dy - 32,
                child: Transform.rotate(angle: heading, child: SizedBox(width: 64, height: 64, child: Center(child: Image.asset(Img.scooter, width: 30, height: 60, fit: BoxFit.contain)))),
              ),
            ],
          ]);
        },
      );
    });
  }
}

/// Map with many riders moving along the streets (admin fleet + rider heat map)
class FleetMap extends StatefulWidget {
  final int riders;
  final bool zones;
  final ValueChanged<int>? onTapRider;
  const FleetMap({super.key, this.riders = 8, this.zones = false, this.onTapRider});
  @override
  State<FleetMap> createState() => _FleetMapState();
}

class _FleetMapState extends State<FleetMap> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 24))..repeat();
  late final List<PathMetric> ms = CityMap.loops.map((p) => p.computeMetrics().first).toList();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (_, box) {
      final sx = box.maxWidth / CityMap.w, sy = box.maxHeight / CityMap.h;
      return AnimatedBuilder(
        animation: c,
        builder: (_, __) => Stack(clipBehavior: Clip.hardEdge, children: [
          Positioned.fill(child: CustomPaint(painter: MapPainter())),
          if (widget.zones) ...[
            for (final z in const [Offset(110, 170), Offset(290, 380), Offset(300, 70)])
              Positioned(
                left: z.dx * sx - 80,
                top: z.dy * sy - 80,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Z.orange.withValues(alpha: .42 + .1 * math.sin(c.value * 20)), Z.yellow.withValues(alpha: .18), Z.yellow.withValues(alpha: 0)])),
                ),
              ),
          ],
          Positioned(left: CityMap.rest.dx * sx - 18, top: CityMap.rest.dy * sy - 46, child: Image.asset(Img.pinRest, width: 36, height: 46)),
          Positioned(left: 250 * sx - 18, top: 228 * sy - 46, child: Image.asset(Img.pinRest, width: 36, height: 46)),
          for (var i = 0; i < widget.riders; i++)
            Builder(builder: (_) {
              final m = ms[i % ms.length];
              final t = ((c.value * (1 + (i % 3) * .25)) + i * .17) % 1.0;
              final tan = m.getTangentForOffset(m.length * t);
              if (tan == null) return const SizedBox();
              final pos = Offset(tan.position.dx * sx, tan.position.dy * sy);
              final ang = math.atan2(tan.vector.dy * sy, tan.vector.dx * sx) + math.pi / 2;
              final busy = i % 3 != 0;
              return Positioned(
                left: pos.dx - 22,
                top: pos.dy - 22,
                child: GestureDetector(
                  onTap: widget.onTapRider == null ? null : () => widget.onTapRider!(i),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Stack(alignment: Alignment.center, children: [
                      Container(width: 30, height: 30, decoration: BoxDecoration(shape: BoxShape.circle, color: (busy ? Z.green : Z.yellowDeep).withValues(alpha: .25))),
                      Transform.rotate(angle: ang, child: Image.asset(Img.scooter, width: 16, height: 30)),
                    ]),
                  ),
                ),
              );
            }),
        ]),
      );
    });
  }
}

/// Small static map with a pulsing home pin (checkout / address)
class MiniMap extends StatefulWidget {
  final String pin;
  const MiniMap({super.key, this.pin = Img.pinHome});
  @override
  State<MiniMap> createState() => _MiniMapState();
}

class _MiniMapState extends State<MiniMap> with SingleTickerProviderStateMixin {
  late final AnimationController pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
  @override
  void dispose() {
    pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: OverflowBox(
        maxWidth: CityMap.w,
        maxHeight: CityMap.h,
        minWidth: CityMap.w,
        minHeight: CityMap.h,
        alignment: const Alignment(.72, .6),
        child: SizedBox(
          width: CityMap.w,
          height: CityMap.h,
          child: AnimatedBuilder(
            animation: pulse,
            builder: (_, __) => Stack(children: [
              Positioned.fill(child: CustomPaint(painter: MapPainter())),
              Positioned(left: CityMap.home.dx - 34, top: CityMap.home.dy - 34, child: _Ping(t: pulse.value, color: Z.yellowDeep, size: 68)),
              Positioned(left: CityMap.home.dx - 22, top: CityMap.home.dy - 54, child: Image.asset(widget.pin, width: 44, height: 56)),
            ]),
          ),
        ),
      ),
    );
  }
}
