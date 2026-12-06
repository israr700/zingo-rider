import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../data.dart';
import 'auth.dart';
import 'misc.dart';
import 'earnings.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});
  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final s = RStore.i;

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

  Widget group(String t, List<Widget> rows) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.fromLTRB(4, 20, 0, 10), child: Text(t, style: Z.h(13, color: Z.sub, w: FontWeight.w800))),
        Box(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4), child: Column(children: rows)),
      ]);

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.of(context).padding;
    final pending = s.docs.where((d) => d.state < 3).length;
    return ListView(
      padding: EdgeInsets.fromLTRB(18, pad.top + 12, 18, 130 + pad.bottom),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(children: [
          Expanded(child: Text('Profile', style: Z.h(28, w: FontWeight.w900))),
          CircleBtn(icon: Icons.settings_rounded, onTap: () => go(context, const RiderSettings())),
        ]),
        const SizedBox(height: 16),
        Reveal(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(gradient: Z.gradSun, borderRadius: BorderRadius.circular(30), boxShadow: Z.glow(Z.yellowDeep, .25)),
            child: Column(children: [
              Row(children: [
                Stack(clipBehavior: Clip.none, children: [
                  const Avatar('Daniel Rivera', size: 74, color: Z.ink),
                  Positioned(
                    right: -4,
                    bottom: -4,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(color: Z.ink, shape: BoxShape.circle),
                      child: const Icon(Icons.verified_rounded, color: Z.yellow, size: 16),
                    ),
                  ),
                ]),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.name, style: Z.h(21)),
                    const SizedBox(height: 3),
                    Text('${s.vehicle} · ${s.plate}', style: Z.t(13, color: Z.ink)),
                    const SizedBox(height: 7),
                    Row(children: [
                      const Tag('GOLD RIDER', color: Z.yellow, bg: Z.ink, icon: Icons.workspace_premium_rounded),
                      const SizedBox(width: 6),
                      Tag('★ 4.92', color: Z.ink, bg: Colors.white.withValues(alpha: .6)),
                    ]),
                  ]),
                ),
              ]),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .55), borderRadius: BorderRadius.circular(20)),
                child: Column(children: [
                  Row(children: [
                    Text('Platinum in 34 trips', style: Z.h(13.5)),
                    const Spacer(),
                    Text('82%', style: Z.h(13.5)),
                  ]),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: .82),
                      duration: const Duration(milliseconds: 1400),
                      curve: Curves.easeOutCubic,
                      builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 8, color: Z.ink, backgroundColor: Colors.white),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _ring(.92, 'Acceptance', Z.green)),
          const SizedBox(width: 10),
          Expanded(child: _ring(.98, 'Completion', Z.blue)),
          const SizedBox(width: 10),
          Expanded(child: _ring(.97, 'On time', Z.orange)),
        ]),
        const SizedBox(height: 14),
        Box(
          color: Z.ink,
          onTap: () => go(context, const LeaderboardScreen()),
          child: Row(children: [
            Image.asset(Img.rwTrophy, width: 54),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('#4 in Green Avenue this week', style: Z.h(15, color: Colors.white)),
                const SizedBox(height: 2),
                Text('Top 3 win a \$100 bonus · 2 days left', style: Z.t(12.5, color: Colors.white60)),
              ]),
            ),
            const Icon(Icons.chevron_right_rounded, color: Z.yellow),
          ]),
        ),
        group('ACCOUNT', [
          RowItem(icon: Icons.person_rounded, title: 'Personal info', sub: '${s.phone} · daniel@mail.com', onTap: () => go(context, const PersonalInfo())),
          RowItem(icon: Icons.electric_scooter_rounded, title: 'Vehicle', sub: '${s.vehicle} · ${s.plate}', color: Z.yellowDeep, onTap: () => go(context, const VehicleScreen())),
          RowItem(
            icon: Icons.folder_shared_rounded,
            title: 'Documents',
            sub: pending == 0 ? 'All verified' : '$pending in review',
            color: Z.blue,
            trailing: pending == 0 ? const Icon(Icons.verified_rounded, color: Z.green) : const Tag('Review', color: Z.orange, bg: Z.orangeSoft),
            onTap: () => go(context, const DocumentsScreen()),
          ),
          RowItem(icon: Icons.account_balance_rounded, title: 'Bank & payouts', sub: 'City Bank •••• 4821', color: Z.green, last: true, onTap: () => go(context, const PayoutsScreen())),
        ]),
        group('PERFORMANCE', [
          RowItem(icon: Icons.star_rounded, title: 'Ratings & compliments', sub: '4.92 from 1,248 ratings', color: Z.yellowDeep, onTap: () => go(context, const RatingsScreen())),
          RowItem(icon: Icons.emoji_events_rounded, title: 'Quests & bonuses', sub: '3 active quests', color: Z.orange, onTap: () => go(context, const QuestsScreen())),
          RowItem(icon: Icons.leaderboard_rounded, title: 'Leaderboard', sub: 'Weekly zone ranking', color: Z.blue, onTap: () => go(context, const LeaderboardScreen())),
          RowItem(icon: Icons.card_giftcard_rounded, title: 'Refer a rider', sub: 'Earn \$75 per friend', color: Z.red, last: true, onTap: () => go(context, const ReferRider())),
        ]),
        group('SUPPORT', [
          RowItem(icon: Icons.support_agent_rounded, title: 'Help & support', sub: 'Chat with us 24/7', onTap: () => go(context, const HelpScreen())),
          RowItem(icon: Icons.health_and_safety_rounded, title: 'Safety center', sub: 'SOS, insurance, trusted contacts', color: Z.red, onTap: () => go(context, const SafetyScreen())),
          RowItem(icon: Icons.menu_book_rounded, title: 'Rider academy', sub: 'Tips to earn more', color: Z.blue, onTap: () => go(context, const AcademyScreen())),
          RowItem(icon: Icons.info_rounded, title: 'About Zingo Rider', sub: 'Version 1.0.0', color: Z.sub, last: true, onTap: () => go(context, const AboutRider())),
        ]),
        const SizedBox(height: 18),
        GhostBtn(
          label: 'Log out',
          icon: Icons.logout_rounded,
          color: Z.red,
          small: false,
          onTap: () async {
            final ok = await confirm(context, title: 'Log out?', body: 'You will go offline and need your phone number to sign in again.', yes: 'Log out');
            if (ok && context.mounted) {
              if (s.online) s.toggle();
              goRoot(context, const RiderLogin());
            }
          },
        ),
        const SizedBox(height: 16),
        Center(child: Text.rich(TextSpan(text: 'Zingo Rider v1.0 · Developed by ', style: Z.t(12), children: [TextSpan(text: 'Israr', style: Z.h(12))]))),
      ],
    );
  }

  Widget _ring(double v, String l, Color c) => Box(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: v),
            duration: const Duration(milliseconds: 1300),
            curve: Curves.easeOutCubic,
            builder: (_, x, __) => Ring(progress: x, size: 62, stroke: 6, color: c, child: Text('${(x * 100).round()}%', style: Z.h(14))),
          ),
          const SizedBox(height: 8),
          Text(l, style: Z.t(12, w: FontWeight.w700)),
        ]),
      );
}

// ───────────────────────── personal info ─────────────────────────
class PersonalInfo extends StatelessWidget {
  const PersonalInfo({super.key});
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Personal info',
      bottom: Btn(label: 'Save changes', dark: true, onTap: () {
        toast(context, 'Profile updated');
        Navigator.pop(context);
      }),
      children: [
        Center(
          child: Stack(clipBehavior: Clip.none, children: [
            const Avatar('Daniel Rivera', size: 100, color: Z.yellowDeep),
            Positioned(right: 0, bottom: 0, child: CircleBtn(icon: Icons.camera_alt_rounded, size: 38, bg: Z.ink, fg: Colors.white, onTap: () => toast(context, 'Photo picker opened'))),
          ]),
        ),
        const SizedBox(height: 20),
        const ZField(label: 'Full name', hint: 'Daniel Rivera', icon: Icons.person_rounded),
        const SizedBox(height: 14),
        const ZField(label: 'Phone', hint: '+1 415 555 0177', icon: Icons.phone_rounded),
        const SizedBox(height: 14),
        const ZField(label: 'Email', hint: 'daniel@mail.com', icon: Icons.mail_rounded),
        const SizedBox(height: 14),
        const ZField(label: 'Emergency contact', hint: 'Maria Rivera · +1 415 555 0102', icon: Icons.contact_emergency_rounded),
        const SizedBox(height: 14),
        const ZField(label: 'Home address', hint: '88 Riverside Dr, Apt 4', icon: Icons.home_rounded),
      ],
    );
  }
}

// ───────────────────────── vehicle ─────────────────────────
class VehicleScreen extends StatefulWidget {
  const VehicleScreen({super.key});
  @override
  State<VehicleScreen> createState() => _VehicleScreenState();
}

class _VehicleScreenState extends State<VehicleScreen> {
  final s = RStore.i;
  static const v = [
    (Icons.electric_scooter_rounded, 'Electric scooter'),
    (Icons.two_wheeler_rounded, 'Motorbike'),
    (Icons.directions_car_rounded, 'Car'),
    (Icons.pedal_bike_rounded, 'Bicycle'),
  ];
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Vehicle',
      sub: 'Used to match the right orders',
      children: [
        Container(
          height: 180,
          decoration: BoxDecoration(gradient: Z.gradMint, borderRadius: BorderRadius.circular(28)),
          child: Center(child: Floaty(child: Image.asset(Img.hero, height: 150))),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < v.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Box(
              padding: const EdgeInsets.all(14),
              border: Border.all(color: s.vehicleType == i ? Z.ink : Colors.transparent, width: 2),
              onTap: () {
                setState(() {
                  s.vehicleType = i;
                  s.vehicle = v[i].$2;
                });
                s.ping();
              },
              child: Row(children: [
                IconTile(v[i].$1, color: s.vehicleType == i ? Z.yellowDeep : Z.sub),
                const SizedBox(width: 12),
                Expanded(child: Text(v[i].$2, style: Z.h(15))),
                Icon(s.vehicleType == i ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: s.vehicleType == i ? Z.ink : Z.hint),
              ]),
            ),
          ),
        const SizedBox(height: 6),
        Box(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            RowItem(icon: Icons.pin_rounded, title: 'Plate number', sub: s.plate, color: Z.blue, onTap: () => toast(context, 'Edit plate number')),
            RowItem(icon: Icons.palette_rounded, title: 'Model & colour', sub: 'Niu MQi+ · Yellow', color: Z.orange, onTap: () => toast(context, 'Edit model')),
            RowItem(icon: Icons.shopping_bag_rounded, title: 'Delivery bag', sub: 'Zingo thermal bag · Large', color: Z.green, last: true, onTap: () => toast(context, 'Gear shop opened')),
          ]),
        ),
      ],
    );
  }
}

// ───────────────────────── documents ─────────────────────────
class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});
  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  final s = RStore.i;
  @override
  Widget build(BuildContext context) {
    final ok = s.docs.where((d) => d.state == 3).length;
    return Page2(
      title: 'Documents',
      sub: '$ok of ${s.docs.length} verified',
      children: [
        Box(
          gradient: Z.gradDark,
          child: Row(children: [
            Ring(progress: ok / s.docs.length, size: 70, stroke: 7, color: Z.yellow, track: Colors.white12, child: Text('$ok/${s.docs.length}', style: Z.h(16, color: Colors.white))),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Keep documents up to date', style: Z.h(15.5, color: Colors.white)),
                const SizedBox(height: 4),
                Text('Expired documents pause your account automatically.', style: Z.t(12.5, color: Colors.white60)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        for (final d in s.docs)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DocTile(
              doc: d,
              onTap: () {
                setState(() => d.state = 1);
                Future.delayed(const Duration(milliseconds: 1400), () {
                  if (mounted) setState(() => d.state = 2);
                  s.ping();
                });
              },
            ),
          ),
        const SizedBox(height: 4),
        GhostBtn(
          label: 'Re-upload registration',
          icon: Icons.upload_rounded,
          small: false,
          onTap: () {
            final d = s.docs[2];
            setState(() => d.state = 1);
            Future.delayed(const Duration(milliseconds: 1400), () {
              if (mounted) setState(() => d.state = 3);
              s.ping();
              if (mounted) toast(context, 'Registration verified ✅');
            });
          },
        ),
      ],
    );
  }
}

// ───────────────────────── ratings ─────────────────────────
class RatingsScreen extends StatelessWidget {
  const RatingsScreen({super.key});
  static const dist = [0.86, 0.09, 0.03, 0.01, 0.01];
  static const reviews = [
    ('Sara K.', 'Super friendly and fast! Food was still hot 🔥', 5, '2d'),
    ('James W.', 'Called me when he could not find the gate. Great service.', 5, '3d'),
    ('Omar F.', 'A bit late but polite.', 4, '5d'),
  ];
  static const comps = [
    (Icons.bolt_rounded, 'Speedy', 214),
    (Icons.sentiment_very_satisfied_rounded, 'Friendly', 188),
    (Icons.inventory_2_rounded, 'Careful', 142),
    (Icons.local_fire_department_rounded, 'Hot food', 120),
  ];

  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Ratings',
      sub: 'Last 500 deliveries',
      children: [
        Box(
          child: Row(children: [
            Column(children: [
              CountUp(value: 4.92, decimals: 2, style: Z.h(42, w: FontWeight.w900)),
              const Stars(4.9, size: 18),
              const SizedBox(height: 4),
              Text('1,248 ratings', style: Z.t(12)),
            ]),
            const SizedBox(width: 18),
            Expanded(
              child: Column(children: [
                for (var i = 0; i < 5; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(children: [
                      Text('${5 - i}', style: Z.h(12)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.0, end: dist[i]),
                            duration: Duration(milliseconds: 900 + i * 150),
                            builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 7, color: Z.yellowDeep, backgroundColor: Z.yellowSoft),
                          ),
                        ),
                      ),
                    ]),
                  ),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        Text('Compliments', style: Z.h(17)),
        const SizedBox(height: 10),
        GridView.count(padding: EdgeInsets.zero, 
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 8,
          childAspectRatio: .78,
          children: [
            for (var i = 0; i < comps.length; i++)
              Reveal(
                delay: i * 80,
                scale: .7,
                child: Box(
                  padding: const EdgeInsets.all(8),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    IconTile(comps[i].$1, color: [Z.yellowDeep, Z.green, Z.blue, Z.orange][i], size: 40),
                    const SizedBox(height: 6),
                    Text('${comps[i].$3}', style: Z.h(15)),
                    FittedBox(child: Text(comps[i].$2, style: Z.t(11.5))),
                  ]),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Recent reviews', style: Z.h(17)),
        const SizedBox(height: 10),
        for (final r in reviews)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Box(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Avatar(r.$1, size: 38, color: Z.blue),
                  const SizedBox(width: 10),
                  Expanded(child: Text(r.$1, style: Z.h(14.5))),
                  Stars(r.$3.toDouble(), size: 14),
                  const SizedBox(width: 6),
                  Text(r.$4, style: Z.t(11.5)),
                ]),
                const SizedBox(height: 8),
                Text(r.$2, style: Z.t(13.5, color: Z.ink)),
              ]),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── leaderboard ─────────────────────────
class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});
  static const rows = [
    ('Ayesha M.', 74, 612.40),
    ('Leo K.', 69, 588.10),
    ('Priya S.', 66, 560.75),
    ('Daniel Rivera', 58, 455.10),
    ('Marco T.', 55, 431.00),
    ('Hana Y.', 51, 402.60),
  ];
  @override
  Widget build(BuildContext context) {
    Widget podium(int i, double h, Color c) => Expanded(
          child: Reveal(
            delay: i * 150,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Avatar(rows[i].$1, size: i == 0 ? 64.0 : 54.0, color: c),
              const SizedBox(height: 6),
              Text(rows[i].$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.h(13)),
              Text('${rows[i].$2} trips', style: Z.t(11.5)),
              const SizedBox(height: 6),
              Container(
                height: h,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(color: c, borderRadius: const BorderRadius.vertical(top: Radius.circular(18))),
                child: Center(child: Text('${i + 1}', style: Z.h(30, color: Colors.white, w: FontWeight.w900))),
              ),
            ]),
          ),
        );
    return Page2(
      title: 'Leaderboard',
      sub: 'Green Avenue · This week',
      children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          podium(1, 100, Z.blue),
          podium(0, 140, Z.yellowDeep),
          podium(2, 80, Z.orange),
        ]),
        Container(height: 4, color: Z.line),
        const SizedBox(height: 16),
        for (var i = 3; i < rows.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Box(
              padding: const EdgeInsets.all(12),
              color: rows[i].$1 == 'Daniel Rivera' ? Z.yellowSoft : Colors.white,
              border: rows[i].$1 == 'Daniel Rivera' ? Border.all(color: Z.yellowDeep, width: 1.5) : null,
              child: Row(children: [
                SizedBox(width: 30, child: Text('#${i + 1}', style: Z.h(15))),
                Avatar(rows[i].$1, size: 40, color: Z.green),
                const SizedBox(width: 10),
                Expanded(child: Text(rows[i].$1 == 'Daniel Rivera' ? 'You' : rows[i].$1, style: Z.h(14.5))),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('${rows[i].$2} trips', style: Z.h(13.5)),
                  Text(Z.money(rows[i].$3), style: Z.t(12)),
                ]),
              ]),
            ),
          ),
        const SizedBox(height: 6),
        Box(
          color: Z.ink,
          child: Row(children: [
            Image.asset(Img.rwMedal, width: 50),
            const SizedBox(width: 12),
            Expanded(child: Text('8 more trips to reach #3 and win the \$100 bonus!', style: Z.h(13.5, color: Colors.white, w: FontWeight.w700))),
          ]),
        ),
      ],
    );
  }
}

// ───────────────────────── refer ─────────────────────────
class ReferRider extends StatelessWidget {
  const ReferRider({super.key});
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Refer a rider',
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(gradient: Z.gradSun, borderRadius: BorderRadius.circular(30)),
          child: Column(children: [
            Floaty(child: Image.asset(Img.rwGift, height: 130)),
            const SizedBox(height: 10),
            Text('Get \$75 for every friend', textAlign: TextAlign.center, style: Z.h(24, w: FontWeight.w900)),
            const SizedBox(height: 6),
            Text('Your friend completes 30 trips in 30 days — you both get paid.', textAlign: TextAlign.center, style: Z.t(13.5, color: Z.ink)),
          ]),
        ),
        const SizedBox(height: 16),
        Box(
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Your code', style: Z.t(12.5, w: FontWeight.w700)),
                Text('RIDE-DANIEL', style: Z.h(22)),
              ]),
            ),
            Btn(label: 'Copy', small: true, dark: true, icon: Icons.copy_rounded, onTap: () => toast(context, 'Code copied')),
          ]),
        ),
        const SizedBox(height: 12),
        Btn(label: 'Share invite link', icon: Icons.share_rounded, onTap: () => toast(context, 'Share sheet opened', icon: Icons.share_rounded)),
        const SizedBox(height: 18),
        Text('Your referrals', style: Z.h(17)),
        const SizedBox(height: 10),
        for (final r in const [('Alex Cruz', 30, true), ('Sam Lee', 12, false), ('Nora P.', 3, false)])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Box(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                Avatar(r.$1, size: 42, color: Z.orange),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.$1, style: Z.h(14.5)),
                    const SizedBox(height: 5),
                    ClipRRect(borderRadius: BorderRadius.circular(5), child: LinearProgressIndicator(value: r.$2 / 30, minHeight: 6, color: r.$3 ? Z.green : Z.yellowDeep, backgroundColor: Z.bg)),
                  ]),
                ),
                const SizedBox(width: 12),
                r.$3 ? const Tag('+\$75 paid') : Text('${r.$2}/30', style: Z.h(13)),
              ]),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── settings ─────────────────────────
class RiderSettings extends StatefulWidget {
  const RiderSettings({super.key});
  @override
  State<RiderSettings> createState() => _RiderSettingsState();
}

class _RiderSettingsState extends State<RiderSettings> {
  final s = RStore.i;
  bool sound = true, vibrate = true, night = false, heat = true, promos = false;
  String lang = 'English';

  void pick(String title, List<String> opts, String cur, ValueChanged<String> on) {
    sheet(
      context,
      ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 16, 20, 20), children: [
        Text(title, style: Z.h(22)),
        const SizedBox(height: 12),
        for (final o in opts)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Box(
              padding: const EdgeInsets.all(14),
              border: Border.all(color: o == cur ? Z.ink : Colors.transparent, width: 2),
              onTap: () {
                on(o);
                Navigator.pop(context);
              },
              child: Row(children: [
                Expanded(child: Text(o, style: Z.h(15))),
                if (o == cur) const Icon(Icons.check_circle_rounded, color: Z.green),
              ]),
            ),
          ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget grp(String t, List<Widget> c) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.fromLTRB(4, 18, 0, 10), child: Text(t, style: Z.h(13, color: Z.sub, w: FontWeight.w800))),
          Box(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4), child: Column(children: c)),
        ]);
    return Page2(
      title: 'Settings',
      children: [
        grp('ORDERS', [
          RowItem(icon: Icons.flash_auto_rounded, title: 'Auto-accept orders', sub: 'Accept matching orders automatically', color: Z.yellowDeep, trailing: ZSwitch(s.autoAccept, (v) {
            setState(() => s.autoAccept = v);
            s.ping();
          })),
          RowItem(icon: Icons.navigation_rounded, title: 'Navigation app', sub: s.nav, color: Z.blue, onTap: () => pick('Navigation app', ['Zingo Maps', 'Google Maps', 'Waze'], s.nav, (v) {
            setState(() => s.nav = v);
            s.ping();
          })),
          RowItem(icon: Icons.local_fire_department_rounded, title: 'Show busy zones', sub: 'Heat map on home screen', color: Z.orange, last: true, trailing: ZSwitch(heat, (v) => setState(() => heat = v))),
        ]),
        grp('ALERTS', [
          RowItem(icon: Icons.volume_up_rounded, title: 'Order sound', sub: 'Loud ring for new requests', trailing: ZSwitch(sound, (v) => setState(() => sound = v))),
          RowItem(icon: Icons.vibration_rounded, title: 'Vibration', color: Z.green, trailing: ZSwitch(vibrate, (v) => setState(() => vibrate = v))),
          RowItem(icon: Icons.campaign_rounded, title: 'Promotions & tips', color: Z.red, last: true, trailing: ZSwitch(promos, (v) => setState(() => promos = v))),
        ]),
        grp('APP', [
          RowItem(icon: Icons.dark_mode_rounded, title: 'Night map', sub: 'Darker map after sunset', color: Z.ink, trailing: ZSwitch(night, (v) => setState(() => night = v))),
          RowItem(icon: Icons.language_rounded, title: 'Language', sub: lang, color: Z.blue, onTap: () => pick('Language', ['English', 'Español', 'Français', 'اردو', 'العربية'], lang, (v) => setState(() => lang = v))),
          RowItem(icon: Icons.privacy_tip_rounded, title: 'Privacy', sub: 'Location & data permissions', color: Z.greenDeep, onTap: () => toast(context, 'Privacy settings opened')),
          RowItem(icon: Icons.delete_forever_rounded, title: 'Delete account', color: Z.red, last: true, onTap: () => confirm(context, title: 'Delete account?', body: 'All your trip history and earnings records will be removed. This cannot be undone.', yes: 'Delete')),
        ]),
      ],
    );
  }
}

// ───────────────────────── help ─────────────────────────
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  static const faqs = [
    ('When do I get paid?', 'Earnings are paid every Monday automatically. You can also cash out instantly any time for a small fee.'),
    ('What if the restaurant is late?', 'Waiting time over 10 minutes is paid. Tap Help on the trip screen to notify support.'),
    ('Customer is not answering', 'Call twice, send a chat and wait 5 minutes. Then report it and you still get paid.'),
    ('How do quests work?', 'Complete the goal within the time window and the bonus is added to your balance immediately.'),
    ('How is my rating calculated?', 'It is the average of your last 500 rated deliveries. Low ratings caused by restaurants are removed.'),
  ];
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Help & support',
      children: [
        Box(
          gradient: Z.gradDark,
          onTap: () => go(context, const RiderChat(name: 'Zingo Support')),
          child: Row(children: [
            Pulse(color: Z.green, size: 60, child: const CircleAvatar(radius: 22, backgroundColor: Z.green, child: Icon(Icons.support_agent_rounded, color: Colors.white))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Chat with support', style: Z.h(16, color: Colors.white)),
                Text('Average reply: under 2 min', style: Z.t(12.5, color: Colors.white60)),
              ]),
            ),
            const Icon(Icons.arrow_forward_rounded, color: Z.yellow),
          ]),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _quick(context, Icons.call_rounded, 'Call us', Z.green)),
          const SizedBox(width: 10),
          Expanded(child: _quick(context, Icons.mail_rounded, 'Email', Z.blue)),
          const SizedBox(width: 10),
          Expanded(child: _quick(context, Icons.store_rounded, 'Hub visit', Z.orange)),
        ]),
        const SizedBox(height: 18),
        Text('Frequently asked', style: Z.h(17)),
        const SizedBox(height: 10),
        for (final f in faqs)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  shape: const RoundedRectangleBorder(),
                  collapsedShape: const RoundedRectangleBorder(),
                  iconColor: Z.yellowDeep,
                  title: Text(f.$1, style: Z.h(14.5, w: FontWeight.w700)),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  children: [Text(f.$2, style: Z.t(13.5))],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _quick(BuildContext context, IconData i, String l, Color c) => Box(
        padding: const EdgeInsets.symmetric(vertical: 14),
        onTap: () => toast(context, '$l…', icon: i, color: c),
        child: Column(children: [
          IconTile(i, color: c),
          const SizedBox(height: 6),
          Text(l, style: Z.h(13)),
        ]),
      );
}

// ───────────────────────── academy ─────────────────────────
class AcademyScreen extends StatelessWidget {
  const AcademyScreen({super.key});
  static const lessons = [
    (Img.rwFire, 'Ride the peaks', 'Where and when to be online for 1.5x pay', '3 min', true),
    (Img.dBurger, 'Pickups like a pro', 'Check items, seal bags, keep food hot', '4 min', true),
    (Img.rwMedal, '5-star handovers', 'Small things customers love', '2 min', false),
    (Img.docShield, 'Ride safe at night', 'Gear, lights and safe routes', '5 min', false),
  ];
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Rider academy',
      sub: '2 of 4 lessons completed',
      children: [
        for (var i = 0; i < lessons.length; i++)
          Reveal(
            delay: i * 80,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Box(
                padding: const EdgeInsets.all(12),
                onTap: () => toast(context, 'Lesson "${lessons[i].$2}" started', icon: Icons.play_circle_rounded),
                child: Row(children: [
                  Container(
                    width: 70,
                    height: 70,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Z.yellowSoft, borderRadius: BorderRadius.circular(20)),
                    child: Image.asset(lessons[i].$1),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(lessons[i].$2, style: Z.h(15)),
                      const SizedBox(height: 2),
                      Text(lessons[i].$3, style: Z.t(12.5)),
                      const SizedBox(height: 6),
                      Tag(lessons[i].$5 ? 'Completed' : '${lessons[i].$4} video', color: lessons[i].$5 ? Z.greenDeep : Z.blue, bg: lessons[i].$5 ? Z.greenSoft : Z.blueSoft, icon: lessons[i].$5 ? Icons.check_rounded : Icons.play_arrow_rounded),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── about ─────────────────────────
class AboutRider extends StatelessWidget {
  const AboutRider({super.key});
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'About',
      children: [
        const SizedBox(height: 10),
        Center(child: Floaty(child: Image.asset(Img.iconRider, width: 120))),
        const SizedBox(height: 12),
        Center(child: Text('Zingo Rider', style: Z.h(26))),
        Center(child: Text('Version 1.0.0 (build 1)', style: Z.t(13))),
        const SizedBox(height: 20),
        Box(
          gradient: Z.gradSun,
          child: Row(children: [
            const Icon(Icons.code_rounded, color: Z.ink, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Developed by Israr', style: Z.h(17)),
                Text('Flutter UI/UX · Zingo food delivery system', style: Z.t(12.5, color: Z.ink)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Box(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            RowItem(icon: Icons.description_rounded, title: 'Partner terms', onTap: () => toast(context, 'Terms opened')),
            RowItem(icon: Icons.privacy_tip_rounded, title: 'Privacy policy', color: Z.blue, onTap: () => toast(context, 'Policy opened')),
            RowItem(icon: Icons.star_rate_rounded, title: 'Rate the app', color: Z.yellowDeep, last: true, onTap: () => toast(context, 'Thanks for rating! ⭐')),
          ]),
        ),
      ],
    );
  }
}
