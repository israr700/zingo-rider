import 'dart:async';
import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../data.dart';
import 'shell.dart';

// ───────────────────────── login ─────────────────────────
class RiderLogin extends StatefulWidget {
  const RiderLogin({super.key});
  @override
  State<RiderLogin> createState() => _RiderLoginState();
}

class _RiderLoginState extends State<RiderLogin> {
  final phone = TextEditingController();
  bool agree = true;

  @override
  void dispose() {
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(children: [
        Container(
          height: 330,
          decoration: const BoxDecoration(gradient: Z.gradSun, borderRadius: BorderRadius.vertical(bottom: Radius.circular(44))),
        ),
        SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(22, 10, 22, 24), children: [
            Row(children: [
              Image.asset(Img.iconRider, width: 42),
              const SizedBox(width: 10),
              Text('Zingo Rider', style: Z.h(18)),
              const Spacer(),
              const Tag('EN', color: Z.ink, bg: Colors.white, icon: Icons.language_rounded),
            ]),
            SizedBox(height: 190, child: Center(child: Floaty(child: Image.asset(Img.riderWave, height: 180)))),
            Reveal(
              child: Box(
                padding: const EdgeInsets.all(20),
                radius: 30,
                shadow: Z.shadow(.1, 30, 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Welcome, partner 👋', style: Z.h(24)),
                  const SizedBox(height: 6),
                  Text('Sign in with your phone number to start delivering.', style: Z.t(14)),
                  const SizedBox(height: 18),
                  Row(children: [
                    Container(
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(color: Z.bg, borderRadius: BorderRadius.circular(18)),
                      child: Row(children: [const Text('🇺🇸', style: TextStyle(fontSize: 20)), const SizedBox(width: 6), Text('+1', style: Z.h(15))]),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: ZField(hint: 'Phone number', icon: Icons.phone_rounded, controller: phone, keyboard: TextInputType.phone)),
                  ]),
                  const SizedBox(height: 14),
                  Row(children: [
                    Checkbox(value: agree, activeColor: Z.green, onChanged: (v) => setState(() => agree = v ?? false)),
                    Expanded(child: Text('I agree to the Partner Terms and Privacy Policy', style: Z.t(12.5))),
                  ]),
                  const SizedBox(height: 10),
                  Btn(label: 'Send code', icon: Icons.sms_rounded, onTap: agree ? () => go(context, const RiderOtp(newRider: false)) : null),
                ]),
              ),
            ),
            const SizedBox(height: 18),
            Reveal(
              delay: 150,
              child: Box(
                color: Z.ink,
                onTap: () => go(context, const RiderOtp(newRider: true)),
                child: Row(children: [
                  Image.asset(Img.rwCoins, width: 54),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('New here? Become a rider', style: Z.h(15.5, color: Colors.white)),
                      const SizedBox(height: 3),
                      Text('Earn up to \$28/hour · Sign up in 5 min', style: Z.t(12.5, color: Colors.white70)),
                    ]),
                  ),
                  const Icon(Icons.arrow_forward_rounded, color: Z.yellow),
                ]),
              ),
            ),
            const SizedBox(height: 18),
            Center(child: Text.rich(TextSpan(text: 'Developed by ', style: Z.t(12), children: [TextSpan(text: 'Israr', style: Z.h(12))]))),
          ]),
        ),
      ]),
    );
  }
}

// ───────────────────────── OTP ─────────────────────────
class RiderOtp extends StatefulWidget {
  final bool newRider;
  const RiderOtp({super.key, required this.newRider});
  @override
  State<RiderOtp> createState() => _RiderOtpState();
}

class _RiderOtpState extends State<RiderOtp> {
  String code = '';
  int secs = 30;
  bool checking = false;
  Timer? t;

  @override
  void initState() {
    super.initState();
    t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (secs > 0 && mounted) setState(() => secs--);
    });
  }

  @override
  void dispose() {
    t?.cancel();
    super.dispose();
  }

  void key(String k) {
    if (checking) return;
    setState(() {
      if (k == '<') {
        if (code.isNotEmpty) code = code.substring(0, code.length - 1);
      } else if (code.length < 4) {
        code += k;
      }
    });
    if (code.length == 4) {
      setState(() => checking = true);
      Future.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        if (widget.newRider) {
          goReplace(context, const SignupFlow());
        } else {
          goRoot(context, const RiderShell());
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const TopBar('Verify number', sub: 'Code sent to +1 415 555 0177'),
          const SizedBox(height: 20),
          Floaty(child: Image.asset(Img.docShield, height: 120)),
          const SizedBox(height: 24),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < 4; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 7),
                width: 62,
                height: 68,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: i == code.length ? Z.yellowDeep : (i < code.length ? Z.green : Z.line), width: 2),
                  boxShadow: i < code.length ? Z.glow(Z.green, .15) : null,
                ),
                child: Center(child: Text(i < code.length ? code[i] : '', style: Z.h(28))),
              ),
          ]),
          const SizedBox(height: 18),
          if (checking)
            const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 3, color: Z.green))
          else
            TextButton(
              onPressed: secs == 0
                  ? () {
                      setState(() => secs = 30);
                      toast(context, 'New code sent');
                    }
                  : null,
              child: Text(secs == 0 ? 'Resend code' : 'Resend in 0:${secs.toString().padLeft(2, '0')}', style: Z.h(14, color: secs == 0 ? Z.greenDeep : Z.hint, w: FontWeight.w700)),
            ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(26, 0, 26, 20),
            child: GridView.count(padding: EdgeInsets.zero, 
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.9,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: [
                for (final k in ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', '<'])
                  k.isEmpty
                      ? const SizedBox()
                      : Tap(
                          onTap: () => key(k),
                          child: Container(
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                            child: Center(child: k == '<' ? const Icon(Icons.backspace_outlined, color: Z.ink) : Text(k, style: Z.h(24))),
                          ),
                        ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

// ───────────────────────── signup flow ─────────────────────────
class SignupFlow extends StatefulWidget {
  const SignupFlow({super.key});
  @override
  State<SignupFlow> createState() => _SignupFlowState();
}

class _SignupFlowState extends State<SignupFlow> {
  int step = 0;
  int vehicle = 0;
  int city = 0;
  final docs = [
    Doc('National ID', Img.docId, 'Front and back, all corners visible'),
    Doc('Driving license', Img.docLicense, 'Must be valid for 6+ months'),
    Doc('Vehicle registration', Img.docReg, 'Registration book or card'),
    Doc('Profile selfie', Img.docSelfie, 'Good light, no sunglasses or cap'),
  ];
  static const steps = ['Personal', 'Vehicle', 'Documents', 'Payout', 'Review'];
  static const vehicles = [
    (Icons.electric_scooter_rounded, 'Scooter', 'Most popular'),
    (Icons.two_wheeler_rounded, 'Motorbike', 'Long distance'),
    (Icons.directions_car_rounded, 'Car', 'Big orders'),
    (Icons.pedal_bike_rounded, 'Bicycle', 'No license needed'),
  ];
  static const cities = ['New York', 'Chicago', 'Austin', 'Miami'];

  bool get docsDone => docs.every((d) => d.state >= 2);

  void upload(Doc d) {
    setState(() => d.state = 1);
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => d.state = 2);
    });
  }

  void next() {
    if (step == 2 && !docsDone) {
      toast(context, 'Please upload all documents', icon: Icons.info_rounded, color: Z.orange);
      return;
    }
    if (step < 4) {
      setState(() => step++);
    } else {
      goReplace(context, const ApprovedScreen());
    }
  }

  Widget body() {
    switch (step) {
      case 0:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Stack(clipBehavior: Clip.none, children: [
            const Avatar('Daniel Rivera', size: 92, color: Z.yellowDeep),
            Positioned(right: -2, bottom: -2, child: CircleBtn(icon: Icons.camera_alt_rounded, size: 36, bg: Z.ink, fg: Colors.white, onTap: () => toast(context, 'Photo picker opened'))),
          ])),
          const SizedBox(height: 22),
          const ZField(label: 'Full name', hint: 'Daniel Rivera', icon: Icons.person_rounded),
          const SizedBox(height: 14),
          const ZField(label: 'Email', hint: 'daniel@mail.com', icon: Icons.mail_rounded, keyboard: TextInputType.emailAddress),
          const SizedBox(height: 14),
          const ZField(label: 'Date of birth', hint: '12 / 04 / 1998', icon: Icons.cake_rounded),
          const SizedBox(height: 18),
          Text('City you will ride in', style: Z.h(15)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < cities.length; i++) ZChip(cities[i], on: city == i, icon: Icons.location_city_rounded, onTap: () => setState(() => city = i)),
          ]),
          const SizedBox(height: 14),
          const ZField(label: 'Referral code (optional)', hint: 'RIDE-XXXX', icon: Icons.card_giftcard_rounded),
        ]);
      case 1:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('How will you deliver?', style: Z.h(22)),
          const SizedBox(height: 6),
          Text('You can change it later from your profile.', style: Z.t(14)),
          const SizedBox(height: 18),
          GridView.count(padding: EdgeInsets.zero, 
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.05,
            children: [
              for (var i = 0; i < vehicles.length; i++)
                Tap(
                  onTap: () => setState(() => vehicle = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: vehicle == i ? Z.ink : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: vehicle == i ? Z.yellow : Z.line, width: 2),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Icon(vehicles[i].$1, size: 38, color: vehicle == i ? Z.yellow : Z.ink),
                        const Spacer(),
                        AnimatedScale(scale: vehicle == i ? 1.0 : 0.0, duration: const Duration(milliseconds: 300), curve: Curves.easeOutBack, child: const Icon(Icons.check_circle_rounded, color: Z.yellow)),
                      ]),
                      const Spacer(),
                      Text(vehicles[i].$2, style: Z.h(17, color: vehicle == i ? Colors.white : Z.ink)),
                      const SizedBox(height: 2),
                      Text(vehicles[i].$3, style: Z.t(12, color: vehicle == i ? Colors.white60 : Z.sub)),
                    ]),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (vehicle != 3) ...[
            const ZField(label: 'Plate number', hint: 'ZG 482', icon: Icons.pin_rounded),
            const SizedBox(height: 14),
            const ZField(label: 'Model & colour', hint: 'Niu MQi+ · Yellow', icon: Icons.palette_rounded),
          ] else
            Box(color: Z.greenSoft, shadow: const [], child: Row(children: [
              const Icon(Icons.eco_rounded, color: Z.greenDeep),
              const SizedBox(width: 10),
              Expanded(child: Text('Bicycle riders get short trips near restaurants and a green bonus every week.', style: Z.t(13, color: Z.greenDeep, w: FontWeight.w600))),
            ])),
        ]);
      case 2:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Upload documents', style: Z.h(22)),
          const SizedBox(height: 6),
          Text('We verify within 24 hours. Your data is encrypted.', style: Z.t(14)),
          const SizedBox(height: 16),
          for (var i = 0; i < docs.length; i++)
            Reveal(
              delay: i * 80,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DocTile(doc: docs[i], onTap: () => upload(docs[i])),
              ),
            ),
        ]);
      case 3:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Where should we pay you?', style: Z.h(22)),
          const SizedBox(height: 6),
          Text('Weekly payouts every Monday, or cash out instantly any time.', style: Z.t(14)),
          const SizedBox(height: 18),
          Box(
            gradient: Z.gradDark,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.account_balance_rounded, color: Z.yellow),
                const SizedBox(width: 8),
                Text('Bank account', style: Z.h(15, color: Colors.white)),
                const Spacer(),
                const Tag('Secure', color: Z.ink, bg: Z.yellow, icon: Icons.lock_rounded),
              ]),
              const SizedBox(height: 22),
              Text('•••• •••• •••• 4821', style: Z.h(22, color: Colors.white)),
              const SizedBox(height: 8),
              Text('DANIEL RIVERA', style: Z.t(12, color: Colors.white60, w: FontWeight.w700)),
            ]),
          ),
          const SizedBox(height: 18),
          const ZField(label: 'Account holder', hint: 'Daniel Rivera', icon: Icons.person_rounded),
          const SizedBox(height: 14),
          const ZField(label: 'Bank name', hint: 'City Bank', icon: Icons.account_balance_rounded),
          const SizedBox(height: 14),
          const ZField(label: 'Account / IBAN', hint: 'US00 0000 0000 4821', icon: Icons.numbers_rounded),
          const SizedBox(height: 14),
          const ZField(label: 'Routing number', hint: '021000021', icon: Icons.route_rounded),
        ]);
      default:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Review & submit', style: Z.h(22)),
          const SizedBox(height: 16),
          Box(
            child: Column(children: [
              RowItem(icon: Icons.person_rounded, title: 'Daniel Rivera', sub: '${cities[city]} · daniel@mail.com', onTap: () => setState(() => step = 0)),
              RowItem(icon: vehicles[vehicle].$1, title: vehicles[vehicle].$2, sub: 'ZG 482 · Yellow', color: Z.yellowDeep, onTap: () => setState(() => step = 1)),
              RowItem(icon: Icons.folder_rounded, title: '4 documents uploaded', sub: 'Pending verification', color: Z.blue, onTap: () => setState(() => step = 2)),
              RowItem(icon: Icons.account_balance_rounded, title: 'City Bank •••• 4821', sub: 'Weekly payouts', color: Z.green, last: true, onTap: () => setState(() => step = 3)),
            ]),
          ),
          const SizedBox(height: 16),
          Box(
            color: Z.yellowSoft,
            shadow: const [],
            child: Row(children: [
              Image.asset(Img.rwGift, width: 54),
              const SizedBox(width: 12),
              Expanded(child: Text('Complete 20 trips in your first week and get a \$50 welcome bonus!', style: Z.t(13.5, color: Z.ink, w: FontWeight.w600))),
            ]),
          ),
        ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(children: [
              CircleBtn(icon: Icons.arrow_back_rounded, size: 44, onTap: () => step == 0 ? Navigator.maybePop(context) : setState(() => step--)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Step ${step + 1} of 5', style: Z.t(12.5, w: FontWeight.w700)),
                  Text(steps[step], style: Z.h(20)),
                ]),
              ),
              Ring(progress: (step + 1) / 5, size: 48, stroke: 5, color: Z.yellowDeep, child: Text('${((step + 1) * 20)}%', style: Z.h(11))),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Row(children: [
              for (var i = 0; i < 5; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    height: 5,
                    decoration: BoxDecoration(color: i <= step ? Z.yellowDeep : Z.line, borderRadius: BorderRadius.circular(5)),
                  ),
                ),
            ]),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 380),
              transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(.08, 0), end: Offset.zero).animate(a), child: c)),
              child: ListView(key: ValueKey(step), padding: const EdgeInsets.fromLTRB(20, 16, 20, 20), children: [body()]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
            child: Btn(label: step == 4 ? 'Submit application' : 'Continue', dark: true, icon: step == 4 ? Icons.send_rounded : null, onTap: next),
          ),
        ]),
      ),
    );
  }
}

class DocTile extends StatelessWidget {
  final Doc doc;
  final VoidCallback onTap;
  const DocTile({super.key, required this.doc, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final s = doc.state;
    final c = [Z.sub, Z.blue, Z.orange, Z.green][s];
    final label = ['Upload', 'Uploading…', 'In review', 'Approved'][s];
    return Box(
      onTap: s == 0 ? onTap : null,
      padding: const EdgeInsets.all(14),
      border: Border.all(color: s == 0 ? Z.line : c.withValues(alpha: .4), width: 1.5),
      child: Row(children: [
        Container(
          width: 62,
          height: 62,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: Z.bg, borderRadius: BorderRadius.circular(18)),
          child: Image.asset(doc.img),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(doc.name, style: Z.h(15)),
            const SizedBox(height: 3),
            Text(doc.hint, style: Z.t(12)),
            if (s == 1) ...[
              const SizedBox(height: 8),
              ClipRRect(borderRadius: BorderRadius.circular(4), child: const LinearProgressIndicator(minHeight: 5, color: Z.blue, backgroundColor: Z.blueSoft)),
            ],
          ]),
        ),
        const SizedBox(width: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: s == 0
              ? Container(
                  key: const ValueKey(0),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: Z.ink, borderRadius: BorderRadius.circular(14)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.upload_rounded, color: Z.yellow, size: 16),
                    const SizedBox(width: 4),
                    Text(label, style: Z.h(12, color: Colors.white)),
                  ]),
                )
              : Tag(label, key: ValueKey(s), color: c, bg: c.withValues(alpha: .12), icon: s == 3 ? Icons.verified_rounded : (s == 2 ? Icons.hourglass_top_rounded : Icons.cloud_upload_rounded)),
        ),
      ]),
    );
  }
}

// ───────────────────────── approved ─────────────────────────
class ApprovedScreen extends StatefulWidget {
  const ApprovedScreen({super.key});
  @override
  State<ApprovedScreen> createState() => _ApprovedScreenState();
}

class _ApprovedScreenState extends State<ApprovedScreen> {
  bool approved = false;
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => approved = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(children: [
        if (approved) const Positioned.fill(child: IgnorePointer(child: Confetti())),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: approved
                  ? Column(key: const ValueKey('a'), children: [
                      const Spacer(),
                      Reveal(scale: .6, child: Image.asset(Img.riderCheer, height: 240)),
                      const SizedBox(height: 20),
                      Text("You're approved! 🎉", style: Z.h(30, w: FontWeight.w900)),
                      const SizedBox(height: 10),
                      Text('Welcome to the Zingo crew, Daniel. Grab your helmet and go online to receive your first order.', textAlign: TextAlign.center, style: Z.t(15)),
                      const SizedBox(height: 20),
                      Row(children: [
                        Expanded(child: _perk(Icons.bolt_rounded, 'Instant\ncash out')),
                        const SizedBox(width: 10),
                        Expanded(child: _perk(Icons.health_and_safety_rounded, 'Trip\ninsurance')),
                        const SizedBox(width: 10),
                        Expanded(child: _perk(Icons.card_giftcard_rounded, '\$50 first\nweek bonus')),
                      ]),
                      const Spacer(),
                      Btn(label: 'Start riding', icon: Icons.electric_scooter_rounded, onTap: () => goRoot(context, const RiderShell())),
                    ])
                  : Column(key: const ValueKey('p'), children: [
                      const Spacer(),
                      Pulse(color: Z.yellowDeep, size: 200, child: Image.asset(Img.docShield, height: 120)),
                      const SizedBox(height: 26),
                      Text('Reviewing your application', style: Z.h(24)),
                      const SizedBox(height: 10),
                      Text('Checking documents and background — this usually takes a few minutes.', textAlign: TextAlign.center, style: Z.t(14.5)),
                      const SizedBox(height: 24),
                      for (final s in ['Identity verified', 'License check', 'Vehicle registration'])
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(children: [
                            const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.4, color: Z.yellowDeep)),
                            const SizedBox(width: 12),
                            Text(s, style: Z.h(14.5, w: FontWeight.w700)),
                          ]),
                        ),
                      const Spacer(),
                    ]),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _perk(IconData i, String t) => Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: Z.yellowSoft, borderRadius: BorderRadius.circular(20)),
        child: Column(children: [
          Icon(i, color: Z.ink),
          const SizedBox(height: 6),
          Text(t, textAlign: TextAlign.center, style: Z.h(12)),
        ]),
      );
}
