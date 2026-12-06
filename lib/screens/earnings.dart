import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../data.dart';
import 'history.dart';

Widget head(String t, {String? action, VoidCallback? onTap}) => Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Row(children: [
        Expanded(child: Text(t, style: Z.h(18))),
        if (action != null)
          Tap(
            onTap: onTap,
            child: Row(children: [
              Text(action, style: Z.h(13.5, color: Z.greenDeep, w: FontWeight.w700)),
              const Icon(Icons.chevron_right_rounded, color: Z.greenDeep, size: 18),
            ]),
          ),
      ]),
    );

class EarningsTab extends StatefulWidget {
  const EarningsTab({super.key});
  @override
  State<EarningsTab> createState() => _EarningsTabState();
}

class _EarningsTabState extends State<EarningsTab> {
  final s = RStore.i;
  int range = 1;
  int bar = 4;
  static const ranges = ['Today', 'Week', 'Month'];
  static const data = [
    [3.2, 5.8, 4.1, 9.4, 7.6, 12.5],
    [48.0, 62.5, 39.8, 71.2, 88.4, 102.6, 42.6],
    [312.0, 405.5, 288.9, 452.3],
  ];
  static const labels = [
    ['12p', '2p', '4p', '6p', '8p', '10p'],
    ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    ['W1', 'W2', 'W3', 'W4'],
  ];
  static const totals = [42.60, 455.10, 1458.70];
  static const tripsN = [6, 58, 196];
  static const hours = ['3h 40m', '31h 15m', '118h'];

  @override
  void initState() {
    super.initState();
    s.addListener(_r);
  }

  @override
  void dispose() {
    s.removeListener(_r);
    super.dispose();
  }

  void _r() {
    if (mounted) setState(() {});
  }

  void cashOut() {
    sheet(context, const CashOutSheet());
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.of(context).padding;
    final vals = data[range];
    final b = bar.clamp(0, vals.length - 1).toInt();
    return ListView(
      padding: EdgeInsets.fromLTRB(18, pad.top + 12, 18, 130 + pad.bottom),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(children: [
          Expanded(child: Text('Earnings', style: Z.h(28, w: FontWeight.w900))),
          CircleBtn(icon: Icons.receipt_long_rounded, onTap: () => go(context, const PayoutsScreen())),
        ]),
        const SizedBox(height: 16),
        Reveal(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(gradient: Z.gradDark, borderRadius: BorderRadius.circular(30), boxShadow: Z.glow(Z.ink, .25)),
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(right: -10, top: -14, child: Floaty(amp: 6, child: Image.asset(Img.rwWallet, width: 96))),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Available balance', style: Z.t(13, color: Colors.white60, w: FontWeight.w700)),
                const SizedBox(height: 6),
                CountUp(value: s.balance, decimals: 2, prefix: '\$', style: Z.h(38, color: Colors.white, w: FontWeight.w900)),
                const SizedBox(height: 4),
                Text('Next auto payout · Monday', style: Z.t(12.5, color: Z.yellow, w: FontWeight.w700)),
                const SizedBox(height: 18),
                Row(children: [
                  Expanded(
                    child: Tap(
                      onTap: cashOut,
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(color: Z.yellow, borderRadius: BorderRadius.circular(16)),
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          const Icon(Icons.bolt_rounded, color: Z.ink),
                          const SizedBox(width: 6),
                          Text('Cash out now', style: Z.h(14.5)),
                        ]),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Tap(
                    onTap: () => go(context, const PayoutsScreen()),
                    child: Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: .1), borderRadius: BorderRadius.circular(16)),
                      child: Center(child: Text('History', style: Z.h(14, color: Colors.white))),
                    ),
                  ),
                ]),
              ]),
            ]),
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: LayoutBuilder(builder: (_, box) {
            final w = box.maxWidth / 3;
            return Stack(children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutBack,
                left: w * range,
                top: 0,
                bottom: 0,
                width: w,
                child: Container(decoration: BoxDecoration(color: Z.ink, borderRadius: BorderRadius.circular(16))),
              ),
              Row(children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() {
                        range = i;
                        bar = data[i].length - 1;
                      }),
                      child: SizedBox(
                        height: 42,
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 250),
                            style: Z.h(14, color: range == i ? Z.yellow : Z.sub, w: FontWeight.w700),
                            child: Text(ranges[i]),
                          ),
                        ),
                      ),
                    ),
                  ),
              ]),
            ]);
          }),
        ),
        const SizedBox(height: 14),
        Box(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Total ${ranges[range].toLowerCase()}', style: Z.t(13, w: FontWeight.w700)),
                  const SizedBox(height: 2),
                  CountUp(key: ValueKey('t$range'), value: range == 0 ? s.today : totals[range], decimals: 2, prefix: '\$', style: Z.h(28)),
                ]),
              ),
              const Tag('+12% vs last', icon: Icons.trending_up_rounded),
            ]),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: Z.yellowSoft, borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                Text(labels[range][b], style: Z.h(13)),
                const Spacer(),
                Text(Z.money(vals[b]), style: Z.h(14, color: Z.ink)),
              ]),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTapDown: (d) {
                final w = MediaQuery.of(context).size.width - 36 - 32;
                setState(() => bar = (d.localPosition.dx / (w / vals.length)).floor().clamp(0, vals.length - 1).toInt());
              },
              child: Bars(key: ValueKey('b$range'), values: vals, labels: labels[range], highlight: b, color: Z.yellowDeep, dim: Z.yellowSoft, height: 160),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _stat(Icons.shopping_bag_rounded, Z.blue, '${range == 0 ? s.tripsToday : tripsN[range]}', 'Trips')),
          const SizedBox(width: 10),
          Expanded(child: _stat(Icons.timer_rounded, Z.orange, hours[range], 'Online')),
          const SizedBox(width: 10),
          Expanded(child: _stat(Icons.volunteer_activism_rounded, Z.green, range == 0 ? '\$9.50' : (range == 1 ? '\$84.00' : '\$290'), 'Tips')),
        ]),
        head('Quests & bonuses', action: 'All', onTap: () => go(context, const QuestsScreen())),
        for (var i = 0; i < quests.length; i++) Reveal(delay: i * 90, child: Padding(padding: const EdgeInsets.only(bottom: 10), child: QuestCard(q: quests[i]))),
        head('Book shifts', action: 'Calendar', onTap: () => go(context, const ShiftsScreen())),
        Box(
          gradient: Z.gradSun,
          onTap: () => go(context, const ShiftsScreen()),
          child: Row(children: [
            Image.asset(Img.rwFire, width: 58),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Tonight 7 PM - 10 PM', style: Z.h(16)),
                const SizedBox(height: 2),
                Text('Guaranteed \$22/h · Green Avenue', style: Z.t(13, color: Z.ink)),
              ]),
            ),
            const Icon(Icons.arrow_forward_rounded, color: Z.ink),
          ]),
        ),
        head('Recent trips', action: 'See all', onTap: () => go(context, const TripsTab(standalone: true))),
        for (final t in trips.take(3)) Padding(padding: const EdgeInsets.only(bottom: 10), child: TripTile(t: t)),
      ],
    );
  }

  Widget _stat(IconData i, Color c, String v, String l) => Box(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconTile(i, color: c, size: 36),
          const SizedBox(height: 10),
          FittedBox(child: Text(v, style: Z.h(17))),
          Text(l, style: Z.t(12)),
        ]),
      );
}

class QuestCard extends StatelessWidget {
  final Quest q;
  const QuestCard({super.key, required this.q});
  @override
  Widget build(BuildContext context) {
    final p = q.done / q.goal;
    return Box(
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        Ring(progress: p, size: 62, stroke: 6, color: Z.yellowDeep, child: Image.asset(q.img, width: 34)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(q.title, style: Z.h(15))),
              Tag('+${Z.money(q.reward)}', color: Z.ink, bg: Z.yellow),
            ]),
            const SizedBox(height: 3),
            Text(q.sub, style: Z.t(12.5)),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: p),
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 7, color: Z.green, backgroundColor: Z.greenSoft),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text('${q.done}/${q.goal}', style: Z.h(12.5)),
            ]),
          ]),
        ),
      ]),
    );
  }
}

// ───────────────────────── cash out ─────────────────────────
class CashOutSheet extends StatefulWidget {
  const CashOutSheet({super.key});
  @override
  State<CashOutSheet> createState() => _CashOutSheetState();
}

class _CashOutSheetState extends State<CashOutSheet> {
  final s = RStore.i;
  int method = 0;
  bool done = false;
  late double amount = s.balance < 10 ? 10.0 : s.balance;

  @override
  Widget build(BuildContext context) {
    if (done) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Reveal(scale: .5, child: Image.asset(Img.stSuccess, height: 150)),
          const SizedBox(height: 12),
          Text('Cash out on its way!', style: Z.h(24)),
          const SizedBox(height: 6),
          Text('${Z.money(amount)} will reach your ${method == 0 ? 'bank account in ~30 min' : 'Zingo Card instantly'}.', textAlign: TextAlign.center, style: Z.t(14)),
          const SizedBox(height: 20),
          Btn(label: 'Done', dark: true, onTap: () => Navigator.pop(context)),
        ]),
      );
    }
    final fee = method == 0 ? 0.50 : 0.0;
    return ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 16, 20, 20), children: [
      Text('Cash out', style: Z.h(24)),
      const SizedBox(height: 4),
      Text('Available ${Z.money(s.balance)}', style: Z.t(13.5)),
      const SizedBox(height: 18),
      Center(child: Text(Z.money(amount), style: Z.h(44, w: FontWeight.w900))),
      Slider(
        value: amount,
        min: 10,
        max: s.balance < 10 ? 10.0 : s.balance,
        activeColor: Z.yellowDeep,
        inactiveColor: Z.yellowSoft,
        onChanged: (v) => setState(() => amount = v),
      ),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (final p in const [.25, .5, 1.0])
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ZChip(p == 1.0 ? 'Max' : '${(p * 100).round()}%', on: (amount - (s.balance * p).clamp(10.0, s.balance < 10 ? 10.0 : s.balance)).abs() < .01, onTap: () => setState(() => amount = (s.balance * p).clamp(10.0, s.balance < 10 ? 10.0 : s.balance).toDouble())),
          ),
      ]),
      const SizedBox(height: 18),
      for (var i = 0; i < 2; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Box(
            onTap: () => setState(() => method = i),
            padding: const EdgeInsets.all(14),
            border: Border.all(color: method == i ? Z.ink : Colors.transparent, width: 2),
            child: Row(children: [
              IconTile(i == 0 ? Icons.account_balance_rounded : Icons.credit_card_rounded, color: i == 0 ? Z.blue : Z.yellowDeep),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(i == 0 ? 'City Bank •••• 4821' : 'Zingo Card', style: Z.h(15)),
                  Text(i == 0 ? 'Instant · \$0.50 fee' : 'Instant · Free', style: Z.t(12.5)),
                ]),
              ),
              Icon(method == i ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: method == i ? Z.ink : Z.hint),
            ]),
          ),
        ),
      const SizedBox(height: 6),
      Row(children: [
        Text('You will receive', style: Z.t(14)),
        const Spacer(),
        Text(Z.money(amount - fee), style: Z.h(17)),
      ]),
      const SizedBox(height: 16),
      SlideToAct(
        label: 'Slide to cash out',
        color: Z.yellowDeep,
        icon: Icons.bolt_rounded,
        onDone: () {
          s.balance -= amount;
          s.ping();
          setState(() => done = true);
        },
      ),
    ]);
  }
}

// ───────────────────────── payouts ─────────────────────────
class PayoutsScreen extends StatelessWidget {
  const PayoutsScreen({super.key});
  static const rows = [
    ('Weekly payout', 'Mon, Dec 1', 412.80, true),
    ('Instant cash out', 'Thu, Nov 27', 60.00, true),
    ('Weekly payout', 'Mon, Nov 24', 386.25, true),
    ('Instant cash out', 'Sat, Nov 22', 45.00, false),
    ('Weekly payout', 'Mon, Nov 17', 441.10, true),
  ];
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Payouts',
      sub: 'Transfers to City Bank •••• 4821',
      actions: [CircleBtn(icon: Icons.download_rounded, onTap: () => toast(context, 'Statement saved as PDF', icon: Icons.picture_as_pdf_rounded))],
      children: [
        Box(
          gradient: Z.gradMint,
          shadow: const [],
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Paid out this year', style: Z.t(13, w: FontWeight.w700)),
                const SizedBox(height: 4),
                CountUp(value: 18240.55, decimals: 2, prefix: '\$', style: Z.h(30, color: Z.greenDeep)),
              ]),
            ),
            Image.asset(Img.rwCoins, width: 70),
          ]),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < rows.length; i++)
          Reveal(
            delay: i * 70,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Box(
                padding: const EdgeInsets.all(14),
                onTap: () => toast(context, 'Payout receipt opened', icon: Icons.receipt_rounded),
                child: Row(children: [
                  IconTile(rows[i].$1.startsWith('Weekly') ? Icons.event_repeat_rounded : Icons.bolt_rounded, color: rows[i].$4 ? Z.green : Z.orange),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(rows[i].$1, style: Z.h(15)),
                      Text(rows[i].$2, style: Z.t(12.5)),
                    ]),
                  ),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(Z.money(rows[i].$3), style: Z.h(15.5)),
                    const SizedBox(height: 3),
                    rows[i].$4 ? const Tag('Completed') : const Tag('Processing', color: Z.orange, bg: Z.orangeSoft),
                  ]),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── quests ─────────────────────────
class QuestsScreen extends StatelessWidget {
  const QuestsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Quests & bonuses',
      sub: 'Complete goals, earn extra',
      children: [
        Box(
          gradient: Z.gradDark,
          child: Row(children: [
            Floaty(child: Image.asset(Img.rwTrophy, width: 80)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Bonus earned this week', style: Z.t(13, color: Colors.white60, w: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('\$65.00', style: Z.h(30, color: Z.yellow)),
                Text('3 quests active · 2 completed', style: Z.t(12.5, color: Colors.white70)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        for (final q in quests) Padding(padding: const EdgeInsets.only(bottom: 10), child: QuestCard(q: q)),
        const SizedBox(height: 6),
        Text('Completed', style: Z.h(17)),
        const SizedBox(height: 10),
        for (final q in const [Quest('Morning hero', '5 trips before 11 AM', Img.rwMedal, 5, 5, 8), Quest('First 50', 'Complete your first 50 trips', Img.rwGift, 50, 50, 50)])
          Padding(padding: const EdgeInsets.only(bottom: 10), child: Opacity(opacity: .75, child: QuestCard(q: q))),
      ],
    );
  }
}

// ───────────────────────── shifts ─────────────────────────
class ShiftsScreen extends StatefulWidget {
  const ShiftsScreen({super.key});
  @override
  State<ShiftsScreen> createState() => _ShiftsScreenState();
}

class _ShiftsScreenState extends State<ShiftsScreen> {
  int day = 0;
  final booked = <String>{'0-1'};
  static const days = ['Sat\n6', 'Sun\n7', 'Mon\n8', 'Tue\n9', 'Wed\n10', 'Thu\n11', 'Fri\n12'];
  static const slots = [
    ('11:00 AM - 2:00 PM', 'Lunch rush', '\$18/h', 'Main Blvd', 4),
    ('7:00 PM - 10:00 PM', 'Dinner peak', '\$22/h', 'Green Avenue', 2),
    ('10:00 PM - 1:00 AM', 'Late night', '\$20/h', 'Riverside', 7),
    ('3:00 PM - 6:00 PM', 'Afternoon', '\$15/h', 'Park Street', 10),
  ];

  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Book shifts',
      sub: '${booked.length} shifts booked this week',
      children: [
        SizedBox(
          height: 76,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => Tap(
              onTap: () => setState(() => day = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 58,
                decoration: BoxDecoration(color: day == i ? Z.ink : Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Center(child: Text(days[i], textAlign: TextAlign.center, style: Z.h(14, color: day == i ? Z.yellow : Z.ink))),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < slots.length; i++)
          Reveal(
            key: ValueKey('$day-$i'),
            delay: i * 70,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Box(
                padding: const EdgeInsets.all(14),
                border: Border.all(color: booked.contains('$day-$i') ? Z.green : Colors.transparent, width: 2),
                child: Row(children: [
                  IconTile(i == 1 ? Icons.local_fire_department_rounded : Icons.schedule_rounded, color: i == 1 ? Z.orange : Z.blue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(slots[i].$1, style: Z.h(14.5)),
                      const SizedBox(height: 2),
                      Text('${slots[i].$2} · ${slots[i].$4}', style: Z.t(12.5)),
                      const SizedBox(height: 6),
                      Row(children: [
                        Tag('Guaranteed ${slots[i].$3}', color: Z.ink, bg: Z.yellowSoft),
                        const SizedBox(width: 6),
                        Text('${slots[i].$5} spots left', style: Z.t(11.5, color: slots[i].$5 < 4 ? Z.red : Z.sub, w: FontWeight.w700)),
                      ]),
                    ]),
                  ),
                  Tap(
                    onTap: () => setState(() {
                      final k = '$day-$i';
                      if (booked.contains(k)) {
                        booked.remove(k);
                        toast(context, 'Shift cancelled', icon: Icons.event_busy_rounded, color: Z.orange);
                      } else {
                        booked.add(k);
                        toast(context, 'Shift booked · ${slots[i].$1}', icon: Icons.event_available_rounded);
                      }
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(color: booked.contains('$day-$i') ? Z.green : Z.ink, borderRadius: BorderRadius.circular(14)),
                      child: Text(booked.contains('$day-$i') ? 'Booked' : 'Book', style: Z.h(13, color: Colors.white)),
                    ),
                  ),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}
