import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../kit/kit.dart';
import 'onboarding.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600))..forward();
  late final AnimationController lines = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..repeat();

  @override
  void initState() {
    super.initState();
    c.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) goReplace(context, const OnboardingScreen());
    });
  }

  @override
  void dispose() {
    c.dispose();
    lines.dispose();
    super.dispose();
  }

  double iv(double a, double b, [Curve curve = Curves.easeOutCubic]) => curve.transform(((c.value - a) / (b - a)).clamp(0.0, 1.0).toDouble());

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return Scaffold(
      body: AnimatedBuilder(
        animation: Listenable.merge([c, lines]),
        builder: (_, __) {
          final icon = iv(.0, .3, Curves.easeOutBack);
          final ride = iv(.35, .85, Curves.easeInOutCubic);
          final text = iv(.25, .5);
          final bar = iv(.3, 1);
          return Container(
            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFF7D9), Color(0xFFFFFFFF)])),
            child: Stack(children: [
              // speed lines
              for (var i = 0; i < 9; i++)
                Positioned(
                  top: 120.0 + i * 62,
                  left: ((lines.value + i * .37) % 1.0) * (w + 200) - 160,
                  child: Container(width: 60.0 + (i % 3) * 40, height: 4, decoration: BoxDecoration(color: (i.isEven ? Z.yellow : Z.green).withValues(alpha: .35), borderRadius: BorderRadius.circular(4))),
                ),
              Align(
                alignment: const Alignment(0, -.25),
                child: Transform.scale(
                  scale: icon,
                  child: Transform.rotate(angle: (1 - icon) * -math.pi, child: Image.asset(Img.iconRider, width: 150)),
                ),
              ),
              Align(
                alignment: const Alignment(0, .14),
                child: Opacity(
                  opacity: text,
                  child: Transform.translate(
                    offset: Offset(0, 30 * (1 - text)),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text.rich(TextSpan(text: 'Zingo ', style: Z.h(40, w: FontWeight.w900), children: [TextSpan(text: 'Rider', style: Z.h(40, color: Z.yellowDeep, w: FontWeight.w900))])),
                      const SizedBox(height: 6),
                      Text('Ride. Deliver. Earn.', style: Z.t(15, w: FontWeight.w700)),
                    ]),
                  ),
                ),
              ),
              Positioned(
                left: -220 + ride * (w + 240),
                bottom: 120,
                child: Image.asset(Img.hero, width: 200),
              ),
              Positioned(
                left: 60,
                right: 60,
                bottom: 70,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(value: bar, minHeight: 6, backgroundColor: Z.line, color: Z.yellowDeep),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 30,
                child: Text.rich(TextSpan(text: 'Developed by ', style: Z.t(12.5), children: [TextSpan(text: 'Israr', style: Z.h(12.5, w: FontWeight.w800))]), textAlign: TextAlign.center),
              ),
            ]),
          );
        },
      ),
    );
  }
}
