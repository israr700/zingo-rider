import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../kit/kit.dart';
import '../data.dart';

// ───────────────────────── notifications ─────────────────────────
class RiderNotifications extends StatefulWidget {
  const RiderNotifications({super.key});
  @override
  State<RiderNotifications> createState() => _RiderNotificationsState();
}

class _RiderNotificationsState extends State<RiderNotifications> {
  final s = RStore.i;
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Notifications',
      sub: '${s.notifs.where((n) => !n.read).length} unread',
      actions: [
        TextButton(
          onPressed: () {
            for (final n in s.notifs) {
              n.read = true;
            }
            s.ping();
            setState(() {});
          },
          child: Text('Read all', style: Z.h(13.5, color: Z.greenDeep)),
        ),
      ],
      children: [
        if (s.notifs.isEmpty) const EmptyState(image: Img.stEmpty, title: 'All caught up', sub: 'New alerts about orders and payouts will appear here.'),
        for (var i = 0; i < s.notifs.length; i++)
          Reveal(
            delay: i * 60,
            child: Dismissible(
              key: ValueKey(s.notifs[i].title),
              direction: DismissDirection.endToStart,
              onDismissed: (_) {
                setState(() => s.notifs.removeAt(i));
                s.ping();
              },
              background: Container(
                margin: const EdgeInsets.only(bottom: 10),
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 22),
                decoration: BoxDecoration(color: Z.redSoft, borderRadius: BorderRadius.circular(22)),
                child: const Icon(Icons.delete_rounded, color: Z.red),
              ),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Box(
                  radius: 22,
                  padding: const EdgeInsets.all(14),
                  color: s.notifs[i].read ? Colors.white : Z.yellowSoft,
                  onTap: () {
                    setState(() => s.notifs[i].read = true);
                    s.ping();
                  },
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    IconTile(s.notifs[i].icon, color: s.notifs[i].color, bg: s.notifs[i].color.withValues(alpha: .14)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(s.notifs[i].title, style: Z.h(14.5))),
                          Text(s.notifs[i].time, style: Z.t(11)),
                        ]),
                        const SizedBox(height: 3),
                        Text(s.notifs[i].body, style: Z.t(13)),
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── chat ─────────────────────────
class RiderChat extends StatefulWidget {
  final String name;
  const RiderChat({super.key, required this.name});
  @override
  State<RiderChat> createState() => _RiderChatState();
}

class _Msg {
  final String text;
  final bool me;
  final String time;
  _Msg(this.text, this.me, this.time);
}

class _RiderChatState extends State<RiderChat> {
  final ctl = TextEditingController();
  final sc = ScrollController();
  bool typing = false;
  late final List<_Msg> msgs = widget.name == 'Zingo Support'
      ? [_Msg('Hi Daniel 👋 This is Maya from Rider Support. How can I help?', false, '8:02 PM')]
      : [
          _Msg('Hi, I am on my way with your order 🛵', true, '7:41 PM'),
          _Msg('Great, thank you! The gate is blue.', false, '7:42 PM'),
        ];
  static const quick = ["I'm outside", 'Arriving in 5 min', 'Stuck in traffic', 'Please come to the gate', 'Order picked up'];

  @override
  void dispose() {
    ctl.dispose();
    sc.dispose();
    super.dispose();
  }

  void send(String t) {
    if (t.trim().isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      msgs.add(_Msg(t.trim(), true, 'Now'));
      typing = true;
    });
    ctl.clear();
    _down();
    Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      setState(() {
        typing = false;
        msgs.add(_Msg(widget.name == 'Zingo Support' ? 'Got it! I am checking this for you right now.' : 'Okay, thanks! 👍', false, 'Now'));
      });
      _down();
    });
  }

  void _down() => Future.delayed(const Duration(milliseconds: 80), () {
        if (sc.hasClients) sc.animateTo(sc.position.maxScrollExtent + 80, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          TopBar(widget.name, sub: typing ? 'typing…' : 'Online · replies fast', actions: [
            CircleBtn(icon: Icons.call_rounded, bg: Z.greenSoft, fg: Z.greenDeep, onTap: () => toast(context, 'Calling ${widget.name}…', icon: Icons.call_rounded)),
          ]),
          Expanded(
            child: ListView.builder(
              controller: sc,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              itemCount: msgs.length + (typing ? 1 : 0),
              itemBuilder: (_, i) {
                if (i == msgs.length) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(top: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                      child: Text('• • •', style: Z.h(16, color: Z.hint)),
                    ),
                  );
                }
                final m = msgs[i];
                return Reveal(
                  dy: 12,
                  child: Align(
                    alignment: m.me ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(top: 8),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .74),
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                      decoration: BoxDecoration(
                        color: m.me ? Z.ink : Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(20),
                          topRight: const Radius.circular(20),
                          bottomLeft: Radius.circular(m.me ? 20 : 6),
                          bottomRight: Radius.circular(m.me ? 6 : 20),
                        ),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(m.text, style: Z.t(14.5, color: m.me ? Colors.white : Z.ink, w: FontWeight.w600)),
                        const SizedBox(height: 3),
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Text(m.time, style: Z.t(10.5, color: m.me ? Colors.white54 : Z.hint)),
                          if (m.me) ...[const SizedBox(width: 4), const Icon(Icons.done_all_rounded, size: 14, color: Z.yellow)],
                        ]),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              children: [
                for (final q in quick) Padding(padding: const EdgeInsets.only(right: 8, bottom: 6), child: ZChip(q, icon: Icons.bolt_rounded, onTap: () => send(q))),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            color: Colors.white,
            child: Row(children: [
              CircleBtn(icon: Icons.photo_camera_rounded, bg: Z.bg, onTap: () => toast(context, 'Camera opened', icon: Icons.photo_camera_rounded)),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: ctl,
                  onSubmitted: send,
                  decoration: InputDecoration(
                    hintText: 'Type a message…',
                    filled: true,
                    fillColor: Z.bg,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              CircleBtn(icon: Icons.send_rounded, bg: Z.yellow, fg: Z.ink, onTap: () => send(ctl.text)),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ───────────────────────── safety center ─────────────────────────
class SafetyScreen extends StatefulWidget {
  const SafetyScreen({super.key});
  @override
  State<SafetyScreen> createState() => _SafetyScreenState();
}

class _SafetyScreenState extends State<SafetyScreen> {
  int hold = 0;
  Timer? t;
  bool sent = false;
  bool share = true;

  @override
  void dispose() {
    t?.cancel();
    super.dispose();
  }

  void start() {
    if (sent) return;
    HapticFeedback.heavyImpact();
    t?.cancel();
    t = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      setState(() => hold++);
      if (hold >= 25) {
        t?.cancel();
        HapticFeedback.vibrate();
        setState(() => sent = true);
      }
    });
  }

  void stop() {
    t?.cancel();
    if (!sent) setState(() => hold = 0);
  }

  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Safety center',
      sub: 'We are here for you 24/7',
      children: [
        const SizedBox(height: 10),
        Center(
          child: GestureDetector(
            onTapDown: (_) => start(),
            onTapUp: (_) => stop(),
            onTapCancel: stop,
            child: Pulse(
              color: sent ? Z.green : Z.red,
              size: 230,
              child: Ring(
                progress: sent ? 1.0 : hold / 25,
                size: 170,
                stroke: 10,
                color: sent ? Z.green : Z.red,
                track: Z.redSoft,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(color: sent ? Z.green : Z.red, shape: BoxShape.circle, boxShadow: Z.glow(sent ? Z.green : Z.red, .4)),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(sent ? Icons.check_rounded : Icons.sos_rounded, color: Colors.white, size: 46),
                    Text(sent ? 'Help is coming' : 'Hold 3 sec', style: Z.h(13, color: Colors.white)),
                  ]),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            sent ? 'Emergency team and your contacts were alerted with your live location.' : 'Press and hold to alert emergency services and Zingo safety team.',
            textAlign: TextAlign.center,
            style: Z.t(13.5),
          ),
        ),
        const SizedBox(height: 22),
        Box(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            RowItem(icon: Icons.share_location_rounded, title: 'Share live trip', sub: 'With 2 trusted contacts', color: Z.blue, trailing: ZSwitch(share, (v) => setState(() => share = v))),
            RowItem(icon: Icons.local_police_rounded, title: 'Call 911', sub: 'Local emergency number', color: Z.red, onTap: () => toast(context, 'Dialling 911…', icon: Icons.call_rounded, color: Z.red)),
            RowItem(icon: Icons.support_agent_rounded, title: 'Safety hotline', sub: 'Zingo team · 24/7', color: Z.green, onTap: () => go(context, const RiderChat(name: 'Zingo Support'))),
            RowItem(icon: Icons.contacts_rounded, title: 'Trusted contacts', sub: 'Maria Rivera, Alex Cruz', color: Z.orange, last: true, onTap: () => toast(context, 'Contacts editor opened')),
          ]),
        ),
        const SizedBox(height: 14),
        Box(
          gradient: Z.gradDark,
          child: Row(children: [
            Image.asset(Img.docShield, width: 64),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Insured on every trip', style: Z.h(15.5, color: Colors.white)),
                const SizedBox(height: 4),
                Text('Accident cover up to \$50,000 while online. Tap to read the policy.', style: Z.t(12.5, color: Colors.white60)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Text('Safety tips', style: Z.h(17)),
        const SizedBox(height: 10),
        for (final tip in const [
          (Icons.sports_motorsports_rounded, 'Always wear a helmet and reflective jacket'),
          (Icons.phone_android_rounded, 'Mount your phone, never hold it while riding'),
          (Icons.nightlight_round, 'Use lights and stay on well-lit roads at night'),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              IconTile(tip.$1, color: Z.yellowDeep, bg: Z.yellowSoft, size: 38),
              const SizedBox(width: 12),
              Expanded(child: Text(tip.$2, style: Z.t(13.5, color: Z.ink, w: FontWeight.w600))),
            ]),
          ),
      ],
    );
  }
}
