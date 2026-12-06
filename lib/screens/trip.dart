import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../kit/kit.dart';
import '../kit/zmap.dart';
import '../data.dart';
import 'misc.dart';

/// Active delivery: to restaurant → pickup → to customer → handover
class TripScreen extends StatefulWidget {
  const TripScreen({super.key});
  @override
  State<TripScreen> createState() => _TripScreenState();
}

class _TripScreenState extends State<TripScreen> with SingleTickerProviderStateMixin {
  int stage = 0;
  late final AnimationController ride = AnimationController(vsync: this, duration: const Duration(seconds: 10));
  final checked = <int>{};
  final pin = TextEditingController();
  bool photo = false;

  static const items = [('1×', 'Smash Double Burger', 'No onions'), ('1×', 'Loaded Fries', 'Extra cheese'), ('2×', 'Coke Zero 330ml', '')];
  static const stageNames = ['To restaurant', 'Pickup', 'To customer', 'Handover'];
  static const stageIcons = [Icons.storefront_rounded, Icons.shopping_bag_rounded, Icons.electric_scooter_rounded, Icons.home_rounded];

  @override
  void initState() {
    super.initState();
    ride.forward();
    ride.addStatusListener((st) {
      if (st == AnimationStatus.completed && mounted && (stage == 0 || stage == 2)) {
        HapticFeedback.mediumImpact();
        toast(context, stage == 0 ? 'You have arrived at Burger Lab' : 'You have arrived at the drop-off', icon: Icons.place_rounded, color: Z.yellow);
      }
    });
  }

  @override
  void dispose() {
    ride.dispose();
    pin.dispose();
    super.dispose();
  }

  void advance() {
    HapticFeedback.lightImpact();
    if (stage == 3) {
      final s = RStore.i;
      s.today += 9.40;
      s.balance += 9.40;
      s.tripsToday++;
      s.ping();
      goReplace(context, const TripComplete());
      return;
    }
    setState(() => stage++);
    if (stage == 2) {
      ride
        ..reset()
        ..forward();
    }
  }

  (IconData, String, String) get turn {
    final p = ride.value;
    if (stage == 0) {
      if (p < .35) return (Icons.straight_rounded, 'Head south on Main Blvd', '${(600 - p * 1000).round()} m');
      if (p < .75) return (Icons.turn_left_rounded, 'Turn left onto 2nd Street', '${(400 - (p - .35) * 800).round().clamp(20, 400)} m');
      return (Icons.place_rounded, 'Burger Lab is on your right', 'Arriving');
    }
    if (p < .3) return (Icons.turn_right_rounded, 'Turn right onto Central Ave', '${(900 - p * 1500).round()} m');
    if (p < .65) return (Icons.straight_rounded, 'Continue on Green Avenue', '1.1 km');
    if (p < .9) return (Icons.turn_slight_right_rounded, 'Keep right toward Park Street', '300 m');
    return (Icons.place_rounded, 'Destination on your left', 'Arriving');
  }

  void call(String who) {
    showDialog(
      context: context,
      builder: (c) => Dialog(
        backgroundColor: Z.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Pulse(color: Z.green, size: 120, child: Avatar(who, size: 70, color: Z.yellowDeep)),
            const SizedBox(height: 14),
            Text(who, style: Z.h(22, color: Colors.white)),
            const SizedBox(height: 4),
            Text('Calling via Zingo · number hidden', style: Z.t(13, color: Colors.white60)),
            const SizedBox(height: 22),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              CircleBtn(icon: Icons.mic_off_rounded, bg: Colors.white12, fg: Colors.white, size: 54, onTap: () {}),
              CircleBtn(icon: Icons.call_end_rounded, bg: Z.red, fg: Colors.white, size: 64, onTap: () => Navigator.pop(c)),
              CircleBtn(icon: Icons.volume_up_rounded, bg: Colors.white12, fg: Colors.white, size: 54, onTap: () {}),
            ]),
          ]),
        ),
      ),
    );
  }

  void issue() {
    sheet(
      context,
      ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 16, 20, 20), children: [
        Text('Report an issue', style: Z.h(22)),
        const SizedBox(height: 4),
        Text('Support replies in under 2 minutes', style: Z.t(13.5)),
        const SizedBox(height: 14),
        Box(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            for (final o in const [
              (Icons.timer_rounded, 'Restaurant is delaying the order'),
              (Icons.phone_missed_rounded, "Customer isn't answering"),
              (Icons.wrong_location_rounded, 'Wrong or unclear address'),
              (Icons.inventory_2_rounded, 'Item missing or damaged'),
              (Icons.car_crash_rounded, 'Accident or vehicle problem'),
              (Icons.cancel_rounded, 'Cancel this delivery'),
            ])
              RowItem(
                icon: o.$1,
                title: o.$2,
                color: o.$1 == Icons.cancel_rounded ? Z.red : Z.orange,
                last: o.$1 == Icons.cancel_rounded,
                onTap: () {
                  Navigator.pop(context);
                  toast(context, 'Support has been notified', icon: Icons.support_agent_rounded);
                },
              ),
          ]),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.of(context).padding;
    final toRest = stage <= 1;
    return Scaffold(
      body: Stack(children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          bottom: 260,
          child: AnimatedBuilder(
            animation: ride,
            builder: (_, __) => toRest
                ? LiveMap(
                    progress: stage == 0 ? ride.value : 1.0,
                    riding: stage == 0,
                    path: CityMap.pickup(),
                    from: CityMap.riderStart,
                    to: CityMap.rest,
                    fromPin: Img.pinRider,
                    toPin: Img.pinRest,
                  )
                : LiveMap(progress: stage == 2 ? ride.value : 1.0, riding: true, path: CityMap.route()),
          ),
        ),
        // top controls + turn banner
        Positioned(
          left: 14,
          right: 14,
          top: pad.top + 8,
          child: Column(children: [
            Row(children: [
              CircleBtn(
                icon: Icons.keyboard_arrow_down_rounded,
                onTap: () async {
                  final ok = await confirm(context, title: 'Leave trip screen?', body: 'The delivery stays active. You can return from the home map.', yes: 'Minimise', color: Z.ink);
                  if (ok && context.mounted) Navigator.pop(context);
                },
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: Z.shadow(.08, 14, 5)),
                child: Text('#ZG-48231', style: Z.h(13)),
              ),
              const SizedBox(width: 8),
              CircleBtn(icon: Icons.sos_rounded, bg: Z.red, fg: Colors.white, onTap: () => go(context, const SafetyScreen())),
            ]),
            const SizedBox(height: 10),
            if (stage == 0 || stage == 2)
              AnimatedBuilder(
                animation: ride,
                builder: (_, __) {
                  final t = turn;
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(gradient: Z.gradDark, borderRadius: BorderRadius.circular(24), boxShadow: Z.glow(Z.ink, .3)),
                    child: Row(children: [
                      Container(width: 52, height: 52, decoration: BoxDecoration(color: Z.yellow, borderRadius: BorderRadius.circular(16)), child: Icon(t.$1, color: Z.ink, size: 32)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(t.$3, style: Z.h(22, color: Colors.white)),
                          Text(t.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.t(13.5, color: Colors.white70)),
                        ]),
                      ),
                      Column(children: [
                        Text('${(8 - ride.value * 8).ceil()} min', style: Z.h(15, color: Z.yellow)),
                        Text(RStore.i.nav, style: Z.t(10.5, color: Colors.white54)),
                      ]),
                    ]),
                  );
                },
              ),
          ]),
        ),
        // bottom panel
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .62),
            decoration: BoxDecoration(color: Z.bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(32)), boxShadow: Z.shadow(.14, 30, -8)),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(18, 10, 18, 16 + pad.bottom),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: Z.line, borderRadius: BorderRadius.circular(9)))),
                const SizedBox(height: 14),
                stepper(),
                const SizedBox(height: 14),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 420),
                  transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SizeTransition(sizeFactor: a, child: c)),
                  child: KeyedSubtree(key: ValueKey(stage), child: panel()),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  Widget stepper() => Row(children: [
        for (var i = 0; i < 4; i++) ...[
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: i == stage ? 40.0 : 30.0,
            height: i == stage ? 40.0 : 30.0,
            decoration: BoxDecoration(
              color: i < stage ? Z.green : (i == stage ? Z.ink : Colors.white),
              shape: BoxShape.circle,
              border: Border.all(color: i <= stage ? Colors.transparent : Z.line, width: 1.5),
            ),
            child: Icon(i < stage ? Icons.check_rounded : stageIcons[i], size: i == stage ? 20.0 : 15.0, color: i < stage ? Colors.white : (i == stage ? Z.yellow : Z.hint)),
          ),
          if (i < 3)
            Expanded(
              child: Container(height: 3, margin: const EdgeInsets.symmetric(horizontal: 4), decoration: BoxDecoration(color: i < stage ? Z.green : Z.line, borderRadius: BorderRadius.circular(3))),
            ),
        ],
      ]);

  Widget person(String name, String sub, String img, {bool rest = false}) => Box(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Container(
            width: 52,
            height: 52,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: rest ? Z.yellowSoft : Z.greenSoft, borderRadius: BorderRadius.circular(16)),
            child: rest ? Image.asset(img) : Center(child: Text(name[0], style: Z.h(22, color: Z.greenDeep))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: Z.h(16)),
              const SizedBox(height: 2),
              Text(sub, maxLines: 2, style: Z.t(12.5)),
            ]),
          ),
          CircleBtn(icon: Icons.chat_bubble_rounded, size: 42, bg: Z.blueSoft, fg: Z.blue, onTap: () => go(context, RiderChat(name: name))),
          const SizedBox(width: 8),
          CircleBtn(icon: Icons.call_rounded, size: 42, bg: Z.greenSoft, fg: Z.greenDeep, onTap: () => call(name)),
        ]),
      );

  Widget title(String t, String s) => Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t, style: Z.h(21)),
            const SizedBox(height: 2),
            Text(s, style: Z.t(13)),
          ]),
        ),
        TextButton.icon(onPressed: issue, icon: const Icon(Icons.flag_rounded, size: 18, color: Z.orange), label: Text('Help', style: Z.h(13, color: Z.orange))),
      ]);

  Widget panel() {
    switch (stage) {
      case 0:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          title('Head to Burger Lab', '0.8 km · Order ready in 6 min'),
          const SizedBox(height: 12),
          person('Burger Lab', '24 Main Blvd · Pickup counter at entrance', Img.dBurger, rest: true),
          const SizedBox(height: 14),
          AnimatedBuilder(
            animation: ride,
            builder: (_, __) => Btn(label: ride.value >= 1 ? "I've arrived" : 'Arrive early', dark: true, icon: Icons.place_rounded, onTap: advance),
          ),
        ]);
      case 1:
        final all = checked.length == items.length;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          title('Collect the order', 'Show code to restaurant staff'),
          const SizedBox(height: 12),
          Box(
            gradient: Z.gradSun,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(children: [
              Text('Order code', style: Z.h(15)),
              const Spacer(),
              Text('4 8 2 1', style: Z.h(28, w: FontWeight.w900)),
            ]),
          ),
          const SizedBox(height: 12),
          Box(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(children: [
              for (var i = 0; i < items.length; i++)
                InkWell(
                  onTap: () => setState(() => checked.contains(i) ? checked.remove(i) : checked.add(i)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(color: checked.contains(i) ? Z.green : Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: checked.contains(i) ? Z.green : Z.line, width: 2)),
                        child: checked.contains(i) ? const Icon(Icons.check_rounded, size: 18, color: Colors.white) : null,
                      ),
                      const SizedBox(width: 12),
                      Text(items[i].$1, style: Z.h(14, color: Z.greenDeep)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(items[i].$2, style: Z.h(14.5, w: FontWeight.w700)),
                          if (items[i].$3.isNotEmpty) Text(items[i].$3, style: Z.t(12, color: Z.orange)),
                        ]),
                      ),
                    ]),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 14),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: all ? 1.0 : 0.45,
            child: IgnorePointer(
              ignoring: !all,
              child: SlideToAct(key: const ValueKey('pick'), label: all ? 'Slide to confirm pickup' : 'Tick all items first', color: Z.green, icon: Icons.shopping_bag_rounded, onDone: advance),
            ),
          ),
        ]);
      case 2:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          title('Deliver to Ali H.', '2.4 km · Leave at door: No'),
          const SizedBox(height: 12),
          person('Ali H.', 'House 14, Green Avenue · Gate is blue, ring twice', ''),
          const SizedBox(height: 10),
          Box(
            color: Z.yellowSoft,
            shadow: const [],
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              const Icon(Icons.sticky_note_2_rounded, color: Z.yellowDeep),
              const SizedBox(width: 10),
              Expanded(child: Text('"Please bring extra ketchup, thanks!"', style: Z.t(13, color: Z.ink, w: FontWeight.w600))),
            ]),
          ),
          const SizedBox(height: 14),
          AnimatedBuilder(
            animation: ride,
            builder: (_, __) => Btn(label: ride.value >= 1 ? "I've arrived" : 'Arrived at drop-off', dark: true, icon: Icons.home_rounded, onTap: advance),
          ),
        ]);
      default:
        final ok = pin.text.length == 4 || photo;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          title('Hand over the order', 'Ask customer for their 4-digit PIN'),
          const SizedBox(height: 12),
          Box(
            child: Column(children: [
              TextField(
                controller: pin,
                maxLength: 4,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                onChanged: (_) => setState(() {}),
                style: Z.h(30).copyWith(letterSpacing: 18),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '• • • •',
                  hintStyle: Z.h(26, color: Z.hint),
                  filled: true,
                  fillColor: Z.bg,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 10),
              Row(children: [
                const Expanded(child: Divider()),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('or', style: Z.t(12))),
                const Expanded(child: Divider()),
              ]),
              const SizedBox(height: 6),
              Tap(
                onTap: () {
                  setState(() => photo = true);
                  toast(context, 'Photo proof attached', icon: Icons.photo_camera_rounded);
                },
                child: Container(
                  height: 54,
                  decoration: BoxDecoration(color: photo ? Z.greenSoft : Z.bg, borderRadius: BorderRadius.circular(16)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(photo ? Icons.check_circle_rounded : Icons.photo_camera_rounded, color: photo ? Z.greenDeep : Z.ink),
                    const SizedBox(width: 8),
                    Text(photo ? 'Photo proof added' : 'Take a photo at the door', style: Z.h(14, color: photo ? Z.greenDeep : Z.ink, w: FontWeight.w700)),
                  ]),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Btn(label: 'Complete delivery', icon: Icons.check_circle_rounded, onTap: ok ? advance : null),
        ]);
    }
  }
}

// ───────────────────────── trip complete ─────────────────────────
class TripComplete extends StatefulWidget {
  const TripComplete({super.key});
  @override
  State<TripComplete> createState() => _TripCompleteState();
}

class _TripCompleteState extends State<TripComplete> {
  int rate = 5;
  final picked = <String>{};
  static const praise = ['Friendly', 'Quick handover', 'Clear address', 'Good tipper'];

  Widget line(String a, String b, {bool bold = false, Color? c}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Text(a, style: bold ? Z.h(16) : Z.t(14)),
          const Spacer(),
          Text(b, style: bold ? Z.h(18, color: Z.greenDeep) : Z.h(14.5, color: c ?? Z.ink, w: FontWeight.w700)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: IgnorePointer(child: Confetti())),
        SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), children: [
            Reveal(scale: .7, child: SizedBox(height: 200, child: Image.asset(Img.riderThumb))),
            const SizedBox(height: 8),
            Center(child: Text('Delivered! Great job 🙌', style: Z.h(26, w: FontWeight.w900))),
            const SizedBox(height: 4),
            Center(child: Text('Trip #ZG-48231 · 3.2 km · 19 min', style: Z.t(13.5))),
            const SizedBox(height: 18),
            Reveal(
              delay: 150,
              child: Box(
                child: Column(children: [
                  Row(children: [
                    Text('You earned', style: Z.h(15)),
                    const Spacer(),
                    CountUp(value: 9.40, decimals: 2, prefix: '\$', style: Z.h(30, color: Z.greenDeep, w: FontWeight.w900)),
                  ]),
                  const SizedBox(height: 6),
                  const Dashed(),
                  const SizedBox(height: 6),
                  line('Base fare', '\$4.20'),
                  line('Distance (3.2 km)', '\$1.80'),
                  line('Peak bonus 1.5x', '+\$1.40', c: Z.orange),
                  line('Customer tip', '+\$2.00', c: Z.greenDeep),
                  const Divider(height: 18),
                  line('Total', '\$9.40', bold: true),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            Reveal(
              delay: 260,
              child: Box(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Rate Ali H.', style: Z.h(16)),
                  const SizedBox(height: 10),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    for (var i = 1; i <= 5; i++)
                      Tap(
                        onTap: () => setState(() => rate = i),
                        child: AnimatedScale(
                          duration: const Duration(milliseconds: 250),
                          scale: i <= rate ? 1.15 : 1.0,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Icon(i <= rate ? Icons.star_rounded : Icons.star_outline_rounded, color: Z.yellowDeep, size: 40),
                          ),
                        ),
                      ),
                  ]),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final p in praise) ZChip(p, on: picked.contains(p), onTap: () => setState(() => picked.contains(p) ? picked.remove(p) : picked.add(p))),
                  ]),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            Box(
              color: Z.ink,
              child: Row(children: [
                Image.asset(Img.rwFire, width: 46),
                const SizedBox(width: 12),
                Expanded(child: Text('Evening rush: 8/10 trips done. 2 more for +\$15!', style: Z.h(13.5, color: Colors.white, w: FontWeight.w700))),
              ]),
            ),
            const SizedBox(height: 18),
            Btn(
              label: 'Find next order',
              icon: Icons.bolt_rounded,
              onTap: () {
                toast(context, 'Thanks! Rating submitted');
                Navigator.pop(context);
              },
            ),
          ]),
        ),
      ]),
    );
  }
}
