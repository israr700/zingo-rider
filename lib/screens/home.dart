import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../kit/kit.dart';
import '../kit/zmap.dart';
import '../data.dart';
import 'trip.dart';
import 'misc.dart';

class HomeTab extends StatefulWidget {
  final ValueChanged<int> onTab;
  final bool active;
  const HomeTab({super.key, required this.onTab, this.active = true});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final s = RStore.i;
  Timer? reqTimer, clock;
  bool showing = false;
  bool zones = true;
  bool wasOnline = false;

  @override
  void initState() {
    super.initState();
    s.addListener(_changed);
    clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (s.online && mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    s.removeListener(_changed);
    reqTimer?.cancel();
    clock?.cancel();
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    if (s.online && !wasOnline) schedule();
    if (!s.online) reqTimer?.cancel();
    wasOnline = s.online;
    setState(() {});
  }

  void schedule([int secs = 6]) {
    reqTimer?.cancel();
    reqTimer = Timer(Duration(seconds: secs), () {
      if (!mounted || !s.online || showing) return;
      // only ring when the rider is actually looking at the home map
      final visible = widget.active && (ModalRoute.of(context)?.isCurrent ?? false);
      if (visible) {
        incoming();
      } else {
        schedule(4);
      }
    });
  }

  Future<void> incoming() async {
    showing = true;
    HapticFeedback.heavyImpact();
    final ok = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: .55),
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (_, __, ___) => const OrderRequest(),
      transitionBuilder: (_, a, __, child) => SlideTransition(
        position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
        child: child,
      ),
    );
    showing = false;
    if (!mounted) return;
    if (ok == true) {
      await go(context, const TripScreen());
      if (mounted && s.online) schedule(15);
    } else {
      toast(context, 'Order declined · Next one is on the way', icon: Icons.close_rounded, color: Z.orange);
      schedule(25);
    }
  }

  String get onlineFor {
    if (s.since == null) return '0:00';
    final d = DateTime.now().difference(s.since!);
    return '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.of(context).padding;
    return Stack(children: [
      Positioned.fill(child: FleetMap(riders: 6, zones: zones)),
      // top fade
      Positioned(
        left: 0,
        right: 0,
        top: 0,
        height: pad.top + 110,
        child: IgnorePointer(
          child: Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Z.bg, Z.bg.withValues(alpha: 0)]))),
        ),
      ),
      Positioned(
        left: 16,
        right: 16,
        top: pad.top + 10,
        child: Row(children: [
          Tap(
            onTap: () => widget.onTab(3),
            child: Stack(clipBehavior: Clip.none, children: [
              const Avatar('Daniel Rivera', size: 46, color: Z.yellowDeep),
              Positioned(
                right: -1,
                bottom: -1,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 15,
                  height: 15,
                  decoration: BoxDecoration(color: s.online ? Z.green : Z.hint, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2.5)),
                ),
              ),
            ]),
          ),
          const Spacer(),
          Tap(
            onTap: () => widget.onTab(1),
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              decoration: BoxDecoration(color: Z.ink, borderRadius: BorderRadius.circular(30), boxShadow: Z.glow(Z.ink, .25)),
              child: Row(children: [
                Container(width: 30, height: 30, decoration: const BoxDecoration(color: Z.yellow, shape: BoxShape.circle), child: const Icon(Icons.attach_money_rounded, size: 20, color: Z.ink)),
                const SizedBox(width: 8),
                CountUp(value: s.today, decimals: 2, prefix: '\$', style: Z.h(18, color: Colors.white)),
              ]),
            ),
          ),
          const Spacer(),
          CircleBtn(icon: Icons.notifications_rounded, badge: s.notifs.where((n) => !n.read).length, onTap: () => go(context, const RiderNotifications())),
        ]),
      ),
      // map controls
      Positioned(
        right: 16,
        top: pad.top + 76,
        child: Column(children: [
          CircleBtn(icon: zones ? Icons.local_fire_department_rounded : Icons.local_fire_department_outlined, fg: zones ? Z.orange : Z.ink, onTap: () => setState(() => zones = !zones)),
          const SizedBox(height: 10),
          CircleBtn(icon: Icons.my_location_rounded, onTap: () => toast(context, 'Map centred on you', icon: Icons.my_location_rounded)),
          const SizedBox(height: 10),
          CircleBtn(icon: Icons.sos_rounded, bg: Z.red, fg: Colors.white, onTap: () => go(context, const SafetyScreen())),
        ]),
      ),
      if (zones)
        Positioned(
          left: 16,
          top: pad.top + 76,
          child: Reveal(
            dx: -20,
            dy: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: Z.shadow(.08, 14, 5)),
              child: Row(children: [
                const Icon(Icons.local_fire_department_rounded, color: Z.orange, size: 18),
                const SizedBox(width: 6),
                Text('Busy zones · 1.5x', style: Z.h(12.5)),
              ]),
            ),
          ),
        ),
      // bottom card
      Positioned(
        left: 14,
        right: 14,
        bottom: 116 + pad.bottom,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          switchInCurve: Curves.easeOutBack,
          transitionBuilder: (c, a) => ScaleTransition(scale: a, child: FadeTransition(opacity: a, child: c)),
          child: s.online ? onlineCard() : offlineCard(),
        ),
      ),
    ]);
  }

  Widget stat(String v, String l, IconData i, Color c) => Expanded(
        child: Column(children: [
          Icon(i, color: c, size: 20),
          const SizedBox(height: 4),
          Text(v, style: Z.h(16)),
          Text(l, style: Z.t(11.5)),
        ]),
      );

  Widget offlineCard() => Box(
        key: const ValueKey('off'),
        radius: 30,
        padding: const EdgeInsets.all(18),
        shadow: Z.shadow(.12, 30, 12),
        child: Column(children: [
          Row(children: [
            Image.asset(Img.riderCoffee, width: 78),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text("You're offline", style: Z.h(20)),
                const SizedBox(height: 4),
                Text('Tap GO to start receiving orders. Dinner rush starts in 25 min!', style: Z.t(13)),
              ]),
            ),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            stat(Z.money(s.today), 'Today', Icons.payments_rounded, Z.green),
            stat('${s.tripsToday}', 'Trips', Icons.shopping_bag_rounded, Z.blue),
            stat('3h 40m', 'Online', Icons.timer_rounded, Z.orange),
            stat('4.92', 'Rating', Icons.star_rounded, Z.yellowDeep),
          ]),
        ]),
      );

  Widget onlineCard() {
    final q = quests.first;
    return Box(
      key: const ValueKey('on'),
      radius: 30,
      padding: const EdgeInsets.all(18),
      gradient: Z.gradDark,
      shadow: Z.glow(Z.ink, .3),
      child: Column(children: [
        Row(children: [
          Pulse(color: Z.green, size: 64, child: Container(width: 34, height: 34, decoration: const BoxDecoration(color: Z.green, shape: BoxShape.circle), child: const Icon(Icons.radar_rounded, color: Colors.white, size: 20))),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Finding orders…', style: Z.h(19, color: Colors.white)),
              const SizedBox(height: 3),
              Text('Online for $onlineFor · Green Avenue', style: Z.t(12.5, color: Colors.white60)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: .1), borderRadius: BorderRadius.circular(12)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.schedule_rounded, size: 13, color: Z.yellow),
              const SizedBox(width: 4),
              Text('~2 min', style: Z.h(11.5, color: Z.yellow)),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: .07), borderRadius: BorderRadius.circular(20)),
          child: Row(children: [
            Image.asset(q.img, width: 42),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(q.title, style: Z.h(13.5, color: Colors.white)),
                  const Spacer(),
                  Text('${q.done}/${q.goal}', style: Z.h(12.5, color: Z.yellow)),
                ]),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(value: q.done / q.goal, minHeight: 7, color: Z.yellow, backgroundColor: Colors.white12),
                ),
                const SizedBox(height: 4),
                Text('${q.goal - q.done} more trips for +${Z.money(q.reward)}', style: Z.t(11.5, color: Colors.white60)),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}

// ───────────────────────── incoming order request ─────────────────────────
class OrderRequest extends StatefulWidget {
  const OrderRequest({super.key});
  @override
  State<OrderRequest> createState() => _OrderRequestState();
}

class _OrderRequestState extends State<OrderRequest> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 15))..forward();

  @override
  void initState() {
    super.initState();
    c.addStatusListener((st) {
      if (st == AnimationStatus.completed && mounted) Navigator.pop(context, false);
    });
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Widget leg(IconData i, Color col, String t, String s, {bool last = false}) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Column(children: [
          Container(width: 34, height: 34, decoration: BoxDecoration(color: col.withValues(alpha: .14), shape: BoxShape.circle), child: Icon(i, size: 18, color: col)),
          if (!last) Container(width: 2, height: 26, margin: const EdgeInsets.symmetric(vertical: 3), color: Z.line),
        ]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 2),
            Text(t, style: Z.h(15)),
            Text(s, style: Z.t(12.5)),
          ]),
        ),
      ]);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Material(
        color: Colors.transparent,
        child: Container(
          margin: EdgeInsets.fromLTRB(12, 0, 12, 12 + MediaQuery.of(context).padding.bottom),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(34)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              AnimatedBuilder(
                animation: c,
                builder: (_, __) => Ring(
                  progress: 1 - c.value,
                  size: 64,
                  stroke: 6,
                  color: c.value > .7 ? Z.red : Z.yellowDeep,
                  child: Text('${(15 - c.value * 15).ceil()}', style: Z.h(20)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Tag('New delivery request', color: Z.orange, bg: Z.orangeSoft, icon: Icons.bolt_rounded),
                  const SizedBox(height: 6),
                  Text.rich(TextSpan(text: '\$9.40 ', style: Z.h(30, w: FontWeight.w900), children: [TextSpan(text: 'est. total', style: Z.t(13))])),
                ]),
              ),
            ]),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Z.bg, borderRadius: BorderRadius.circular(20)),
              child: Row(children: [
                Expanded(child: _m('\$7.40', 'Trip pay')),
                Expanded(child: _m('+\$2.00', 'Tip')),
                Expanded(child: _m('3.2 km', 'Distance')),
                Expanded(child: _m('21 min', 'Est. time')),
              ]),
            ),
            const SizedBox(height: 14),
            leg(Icons.storefront_rounded, Z.green, 'Burger Lab', 'Pickup · 0.8 km away · Ready in 6 min'),
            leg(Icons.home_rounded, Z.yellowDeep, 'Ali H. · Green Avenue', 'Drop-off · 2.4 km from restaurant', last: true),
            const SizedBox(height: 12),
            Wrap(spacing: 6, runSpacing: 6, children: const [
              Tag('2 items', color: Z.blue, bg: Z.blueSoft, icon: Icons.shopping_bag_rounded),
              Tag('Paid online', icon: Icons.credit_card_rounded),
              Tag('Peak 1.5x', color: Z.orange, bg: Z.orangeSoft, icon: Icons.local_fire_department_rounded),
            ]),
            const SizedBox(height: 16),
            SlideToAct(label: 'Slide to accept', color: Z.green, icon: Icons.electric_scooter_rounded, onDone: () => Navigator.pop(context, true)),
            const SizedBox(height: 6),
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Decline', style: Z.h(14.5, color: Z.red, w: FontWeight.w700))),
          ]),
        ),
      ),
    );
  }

  Widget _m(String v, String l) => Column(children: [
        Text(v, style: Z.h(14.5)),
        const SizedBox(height: 2),
        Text(l, style: Z.t(11)),
      ]);
}
