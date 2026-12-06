import 'dart:math' as math;
import 'dart:ui' as ui;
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

  // ── static city layout (map units 400 x 520) ──
  static const _major = [
    [Offset(-10, 118), Offset(410, 118), 22.0],
    [Offset(-10, 316), Offset(410, 316), 24.0],
    [Offset(170, -10), Offset(170, 530), 22.0],
    [Offset(322, -10), Offset(322, 530), 20.0],
  ];
  static const _minor = [
    [Offset(-10, 228), Offset(170, 228), 11.0],
    [Offset(250, -10), Offset(250, 316), 11.0],
    [Offset(90, 316), Offset(90, 465), 11.0],
    [Offset(170, 420), Offset(410, 420), 11.0],
    [Offset(-10, 52), Offset(170, 52), 7.0],
    [Offset(96, 118), Offset(96, 228), 7.0],
    [Offset(170, 186), Offset(322, 186), 7.0],
    [Offset(372, 118), Offset(372, 316), 7.0],
    [Offset(322, 52), Offset(410, 52), 7.0],
    [Offset(-10, 388), Offset(90, 388), 7.0],
    [Offset(250, 316), Offset(250, 420), 7.0],
  ];
  static const _parks = [Rect.fromLTWH(8, 236, 154, 68), Rect.fromLTWH(334, 330, 80, 82), Rect.fromLTWH(184, 330, 54, 32)];
  static const _arterialFill = Color(0xFFFFE9A8);
  static const _arterialCase = Color(0xFFF1CF6A);

  static bool _onRoad(Rect r) {
    for (final l in [..._major, ..._minor]) {
      final a = l[0] as Offset, b = l[1] as Offset, w = (l[2] as double) / 2 + 4;
      final road = Rect.fromPoints(a, b).inflate(w);
      if (road.overlaps(r)) return true;
    }
    for (final p in _parks) {
      if (p.inflate(3).overlaps(r)) return true;
    }
    if (r.bottom > 452) return true; // river bank
    return false;
  }

  static List<Rect>? _bld;
  static List<Rect> get buildings {
    if (_bld != null) return _bld!;
    final rnd = math.Random(7);
    final out = <Rect>[];
    for (double y = 4; y < 460; y += 15) {
      for (double x = 4; x < 404; x += 15) {
        if (rnd.nextDouble() < .16) continue;
        final w = 8 + rnd.nextDouble() * 9, h = 7 + rnd.nextDouble() * 9;
        final r = Rect.fromLTWH(x + rnd.nextDouble() * 3, y + rnd.nextDouble() * 3, w, h);
        if (!_onRoad(r)) out.add(r);
      }
    }
    return _bld = out;
  }

  static ui.Picture? _base;
  static ui.Picture get base => _base ??= _drawBase();

  static void _label(Canvas c, String t, Offset at, {double angle = 0, Color color = const Color(0xFF6E7681), double size = 8.5, bool italic = false}) {
    TextPainter tp(Paint? stroke) => TextPainter(
          text: TextSpan(
            text: t,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: size,
              fontWeight: FontWeight.w600,
              fontStyle: italic ? FontStyle.italic : FontStyle.normal,
              letterSpacing: .6,
              foreground: stroke,
              color: stroke == null ? color : null,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
    final halo = tp(Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.white.withValues(alpha: .92));
    final fill = tp(null);
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(angle);
    halo.paint(c, Offset(-halo.width / 2, -halo.height / 2));
    fill.paint(c, Offset(-fill.width / 2, -fill.height / 2));
    c.restore();
  }

  static ui.Picture _drawBase() {
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(const Rect.fromLTWH(0, 0, CityMap.w, CityMap.h), Paint()..color = const Color(0xFFF2F0EB));

    // water
    final river = Path()
      ..moveTo(-10, 466)
      ..cubicTo(80, 446, 140, 500, 230, 484)
      ..cubicTo(300, 472, 350, 496, 410, 482)
      ..lineTo(410, 530)
      ..lineTo(-10, 530)
      ..close();
    c.drawPath(river, Paint()..color = const Color(0xFFA8D5F0));
    c.drawPath(
        river,
        Paint()
          ..color = const Color(0xFF8CC6E8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2);

    // parks
    for (final p in _parks) {
      c.drawRRect(RRect.fromRectAndRadius(p, const Radius.circular(6)), Paint()..color = const Color(0xFFC8E7BF));
    }
    final walk = Paint()
      ..color = const Color(0xFFE9F4E2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    c.drawPath(
        Path()
          ..moveTo(14, 296)
          ..quadraticBezierTo(70, 250, 156, 280),
        walk);
    c.drawPath(
        Path()
          ..moveTo(340, 404)
          ..quadraticBezierTo(380, 360, 410, 340),
        walk);
    final tree = Paint()..color = const Color(0xFFAFD9A1);
    final rnd = math.Random(3);
    for (final p in _parks) {
      for (var i = 0; i < (p.width * p.height / 260).round(); i++) {
        c.drawCircle(Offset(p.left + 5 + rnd.nextDouble() * (p.width - 10), p.top + 5 + rnd.nextDouble() * (p.height - 10)), 2.2 + rnd.nextDouble() * 2.6, tree);
      }
    }

    // buildings with a soft 3D edge
    final bEdge = Paint()..color = const Color(0xFFDCD7CC);
    final bFill = Paint()..color = const Color(0xFFE8E4DC);
    for (final b in buildings) {
      c.drawRRect(RRect.fromRectAndRadius(b.shift(const Offset(.8, 1.2)), const Radius.circular(1.5)), bEdge);
      c.drawRRect(RRect.fromRectAndRadius(b, const Radius.circular(1.5)), bFill);
    }

    // roads: casing first, then fill
    void road(List l, Color casing) {
      final a = l[0] as Offset, b = l[1] as Offset, w = l[2] as double;
      c.drawLine(
          a,
          b,
          Paint()
            ..color = casing
            ..strokeWidth = w + 2.4
            ..strokeCap = StrokeCap.square);
    }

    void roadFill(List l, Color fill) {
      final a = l[0] as Offset, b = l[1] as Offset, w = l[2] as double;
      c.drawLine(
          a,
          b,
          Paint()
            ..color = fill
            ..strokeWidth = w
            ..strokeCap = StrokeCap.square);
    }

    for (final l in _minor) {
      road(l, const Color(0xFFDCD8CF));
    }
    for (final l in _minor) {
      roadFill(l, Colors.white);
    }
    for (var i = 0; i < _major.length; i++) {
      final art = i == 1 || i == 2;
      road(_major[i], art ? _arterialCase : const Color(0xFFD3CEC3));
    }
    for (var i = 0; i < _major.length; i++) {
      final art = i == 1 || i == 2;
      roadFill(_major[i], art ? _arterialFill : Colors.white);
    }
    // lane markings on major roads
    final lane = Paint()
      ..color = Colors.white.withValues(alpha: .9)
      ..strokeWidth = 1;
    for (double x = 0; x < CityMap.w; x += 14) {
      c.drawLine(Offset(x, 316), Offset(x + 7, 316), lane);
    }
    for (double y = 0; y < CityMap.h; y += 14) {
      c.drawLine(Offset(170, y), Offset(170, y + 7), lane);
    }
    final lane2 = Paint()
      ..color = const Color(0xFFE6E2DA)
      ..strokeWidth = .9;
    for (double x = 0; x < CityMap.w; x += 14) {
      c.drawLine(Offset(x, 118), Offset(x + 7, 118), lane2);
    }
    for (double y = 0; y < CityMap.h; y += 14) {
      c.drawLine(Offset(322, y), Offset(322, y + 7), lane2);
    }
    // crossings
    final zebra = Paint()..color = Colors.white;
    for (final x in const [170.0, 322.0]) {
      for (final y in const [118.0, 316.0]) {
        for (var k = -3; k <= 3; k++) {
          c.drawRect(Rect.fromCenter(center: Offset(x + k * 3.2, y - 16), width: 1.6, height: 5), zebra);
        }
      }
    }

    _label(c, 'GREEN AVENUE', const Offset(250, 316), color: const Color(0xFF8A6A12));
    _label(c, 'MAIN BLVD', const Offset(170, 64), angle: math.pi / 2, color: const Color(0xFF8A6A12));
    _label(c, 'PARK STREET', const Offset(322, 236), angle: math.pi / 2);
    _label(c, 'CANAL ROAD', const Offset(60, 118));
    _label(c, 'Central Park', const Offset(84, 272), color: const Color(0xFF3E8A3A), size: 9, italic: true);
    _label(c, 'Riverside', const Offset(250, 500), color: const Color(0xFF2F7FB5), size: 10, italic: true);
    _label(c, 'Oak St', const Offset(250, 164), angle: math.pi / 2, size: 7.5);
    _label(c, 'Elm St', const Offset(56, 228), size: 7.5);
    return rec.endRecording();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / CityMap.w, size.height / CityMap.h);
    canvas.drawPicture(base);

    final p = path;
    if (showRoute && p != null) {
      final m = p.computeMetrics().first;
      final at = m.length * progress.clamp(0.0, 1.0).toDouble();
      Paint st(Color c, double w) => Paint()
        ..color = c
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final ahead = m.extractPath(at, m.length);
      final done = m.extractPath(0, at);
      canvas.drawPath(done, st(const Color(0xFF8E9A93), 9));
      canvas.drawPath(done, st(const Color(0xFFB9C3BD), 6));
      canvas.drawPath(ahead, st(Color.lerp(routeColor, Colors.black, .35)!, 10));
      canvas.drawPath(ahead, st(routeColor, 7));
      // moving chevrons show live direction
      final chev = Paint()
        ..color = Colors.white.withValues(alpha: .9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      for (double d = at + 10 + dash * 22; d < m.length - 8; d += 22) {
        final t = m.getTangentForOffset(d);
        if (t == null) continue;
        final ang = math.atan2(t.vector.dy, t.vector.dx);
        canvas.save();
        canvas.translate(t.position.dx, t.position.dy);
        canvas.rotate(ang);
        canvas.drawPath(
            Path()
              ..moveTo(-2, -2.6)
              ..lineTo(1.4, 0)
              ..lineTo(-2, 2.6),
            chev);
        canvas.restore();
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant MapPainter old) => old.progress != progress || old.dash != dash || old.showRoute != showRoute || old.path != path;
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
      final heading = math.atan2(v.dy * sy, v.dx * sx) - math.pi / 2; // scooter art faces down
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
              final ang = math.atan2(tan.vector.dy * sy, tan.vector.dx * sx) - math.pi / 2; // art faces down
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
