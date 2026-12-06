import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'kit/kit.dart';

/// Unique "arc dock": a curved panel with a big GO ONLINE power button in the
/// centre. Tabs sit on the arc, the active one gets a sliding yellow capsule.
class ArcDock extends StatefulWidget {
  final int index;
  final ValueChanged<int> onTap;
  final bool online;
  final VoidCallback onGo;
  const ArcDock({super.key, required this.index, required this.onTap, required this.online, required this.onGo});
  @override
  State<ArcDock> createState() => _ArcDockState();
}

class _ArcDockState extends State<ArcDock> with TickerProviderStateMixin {
  late final AnimationController spin = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
  late final AnimationController press = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  static const icons = [Icons.map_outlined, Icons.account_balance_wallet_outlined, Icons.history_rounded, Icons.person_outline_rounded];
  static const active = [Icons.map_rounded, Icons.account_balance_wallet_rounded, Icons.history_rounded, Icons.person_rounded];
  static const labels = ['Home', 'Earnings', 'Trips', 'Profile'];

  @override
  void dispose() {
    spin.dispose();
    press.dispose();
    super.dispose();
  }

  Widget tab(int i, double lift) {
    final on = i == widget.index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.lightImpact();
          widget.onTap(i);
        },
        child: Transform.translate(
          offset: Offset(0, -lift),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOutBack,
              width: on ? 54 : 40,
              height: 34,
              decoration: BoxDecoration(color: on ? Z.yellow : Colors.transparent, borderRadius: BorderRadius.circular(20)),
              child: Icon(on ? active[i] : icons[i], color: on ? Z.ink : Z.hint, size: 22),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              style: TextStyle(fontSize: 11, fontWeight: on ? FontWeight.w900 : FontWeight.w600, color: on ? Z.ink : Z.hint),
              child: Text(labels[i]),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    final on = widget.online;
    return SizedBox(
      height: 112 + bottom,
      child: Stack(clipBehavior: Clip.none, alignment: Alignment.bottomCenter, children: [
        Positioned(left: 0, right: 0, bottom: 0, height: 84 + bottom, child: CustomPaint(painter: _ArcPainter())),
        Positioned(
          left: 8,
          right: 8,
          bottom: bottom,
          height: 84,
          child: Row(children: [
            tab(0, 0),
            tab(1, 6),
            const SizedBox(width: 104),
            tab(2, 6),
            tab(3, 0),
          ]),
        ),
        // GO button
        Positioned(
          bottom: bottom + 34,
          child: GestureDetector(
            onTap: () {
              HapticFeedback.heavyImpact();
              press.forward(from: 0);
              widget.onGo();
            },
            child: AnimatedBuilder(
              animation: Listenable.merge([spin, press]),
              builder: (_, __) {
                final p = Curves.elasticOut.transform(press.value);
                return Transform.scale(
                  scale: .9 + .1 * p,
                  child: SizedBox(
                    width: 92,
                    height: 92,
                    child: Stack(alignment: Alignment.center, children: [
                      if (on)
                        Container(
                          width: 92,
                          height: 92,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: Z.green.withValues(alpha: .18 + .12 * math.sin(spin.value * math.pi * 6).abs())),
                        ),
                      Transform.rotate(
                        angle: spin.value * math.pi * 2,
                        child: CustomPaint(size: const Size(84, 84), painter: _DashRing(on ? Z.green : Z.yellowDeep)),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: on ? Z.grad : Z.gradDark,
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: Z.glow(on ? Z.green : Z.ink, .45),
                        ),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.power_settings_new_rounded, color: on ? Colors.white : Z.yellow, size: 24),
                          Text(on ? 'ONLINE' : 'GO', style: TextStyle(color: on ? Colors.white : Z.yellow, fontSize: on ? 9.5 : 13, fontWeight: FontWeight.w900, letterSpacing: .6)),
                        ]),
                      ),
                    ]),
                  ),
                );
              },
            ),
          ),
        ),
      ]),
    );
  }
}

class _ArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final cx = s.width / 2;
    const r = 30.0;
    final p = Path()
      ..moveTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(cx - 74, 0)
      ..cubicTo(cx - 44, 0, cx - 46, -30, cx, -30)
      ..cubicTo(cx + 46, -30, cx + 44, 0, cx + 74, 0)
      ..lineTo(s.width - r, 0)
      ..quadraticBezierTo(s.width, 0, s.width, r)
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
    canvas.drawShadow(p, Z.ink.withValues(alpha: .4), 16, false);
    canvas.drawPath(p, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

class _DashRing extends CustomPainter {
  final Color c;
  _DashRing(this.c);
  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final rect = Offset.zero & s;
    for (var i = 0; i < 12; i++) {
      canvas.drawArc(rect.deflate(2), i * math.pi / 6, math.pi / 10, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashRing o) => o.c != c;
}
