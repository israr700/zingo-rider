import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../kit/video.dart';
import 'auth.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  final pc = PageController();
  int page = 0;
  late final AnimationController orbit = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();

  static const titles = ['Earn on your\nown schedule', 'Get paid\nevery single day', 'Your safety\ncomes first'];
  static const subs = [
    'Go online whenever you want. Ride in busy zones, pick up hot food and deliver smiles across the city.',
    'Track every trip, tip and bonus live. Cash out instantly to your bank or wallet — no waiting.',
    'Insurance on every trip, 24/7 rider support, live trip sharing and a one-tap SOS button.',
  ];
  static const accents = [Z.yellowDeep, Z.green, Z.blue];

  @override
  void dispose() {
    pc.dispose();
    orbit.dispose();
    super.dispose();
  }

  void next() {
    if (page < 2) {
      pc.nextPage(duration: const Duration(milliseconds: 520), curve: Curves.easeOutCubic);
    } else {
      goReplace(context, const RiderLogin());
    }
  }

  Widget art(int i) {
    if (i == 0) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 30),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(36), boxShadow: Z.shadow(.12, 30, 14)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(36),
          child: AspectRatio(
            aspectRatio: .78,
            child: Stack(fit: StackFit.expand, children: [
              VideoBox(asset: Img.vRide, fallback: Container(color: Z.yellowSoft, child: Center(child: Image.asset(Img.hero, width: 220)))),
              Positioned(
                left: 14,
                top: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
                  child: Row(children: [
                    const Icon(Icons.bolt_rounded, color: Z.yellowDeep, size: 18),
                    const SizedBox(width: 4),
                    Text('1.5x peak pay', style: Z.h(12.5)),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      );
    }
    final center = i == 1 ? Img.rwWallet : Img.docShield;
    final sats = i == 1 ? [Img.rwCoins, Img.rwGift, Img.rwTrophy] : [Img.docId, Img.docSelfie, Img.docLicense];
    return AnimatedBuilder(
      animation: orbit,
      builder: (_, __) => SizedBox(
        height: 320,
        child: Stack(alignment: Alignment.center, children: [
          Container(width: 280, height: 280, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: accents[i].withValues(alpha: .25), width: 2))),
          Container(width: 200, height: 200, decoration: BoxDecoration(shape: BoxShape.circle, color: accents[i].withValues(alpha: .1))),
          Floaty(child: Image.asset(center, width: 170)),
          for (var k = 0; k < 3; k++)
            Transform.translate(
              offset: Offset(math.cos(orbit.value * 2 * math.pi + k * 2.1) * 138, math.sin(orbit.value * 2 * math.pi + k * 2.1) * 138),
              child: Container(
                width: 66,
                height: 66,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: Z.shadow(.1, 16, 6)),
                child: Image.asset(sats[k]),
              ),
            ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
            child: Row(children: [
              Image.asset(Img.iconRider, width: 40),
              const SizedBox(width: 10),
              Text('Zingo Rider', style: Z.h(18)),
              const Spacer(),
              TextButton(onPressed: () => goReplace(context, const RiderLogin()), child: Text('Skip', style: Z.h(14, color: Z.sub, w: FontWeight.w700))),
            ]),
          ),
          Expanded(
            child: PageView.builder(
              controller: pc,
              itemCount: 3,
              onPageChanged: (v) => setState(() => page = v),
              itemBuilder: (_, i) => Column(children: [
                const SizedBox(height: 16),
                Expanded(child: Center(child: art(i))),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 14, 28, 0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Reveal(key: ValueKey('t$i'), child: Text(titles[i], style: Z.h(32, w: FontWeight.w900))),
                    const SizedBox(height: 12),
                    Reveal(key: ValueKey('s$i'), delay: 120, child: Text(subs[i], style: Z.t(15))),
                  ]),
                ),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 18, 28, 20),
            child: Row(children: [
              for (var i = 0; i < 3; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  margin: const EdgeInsets.only(right: 6),
                  width: page == i ? 28.0 : 8.0,
                  height: 8,
                  decoration: BoxDecoration(color: page == i ? accents[page] : Z.line, borderRadius: BorderRadius.circular(8)),
                ),
              const Spacer(),
              Tap(
                onTap: next,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutBack,
                  height: 62,
                  width: page == 2 ? 170.0 : 62.0,
                  decoration: BoxDecoration(gradient: Z.gradDark, borderRadius: BorderRadius.circular(31), boxShadow: Z.glow(Z.ink, .25)),
                  child: Center(
                    child: FittedBox(
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        if (page == 2) ...[Text('Start riding', style: Z.h(15, color: Colors.white)), const SizedBox(width: 8)],
                        const Icon(Icons.arrow_forward_rounded, color: Z.yellow),
                      ]),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
