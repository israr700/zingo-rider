import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../data.dart';
import '../dock.dart';
import 'home.dart';
import 'earnings.dart';
import 'history.dart';
import 'profile.dart';

class RiderShell extends StatefulWidget {
  const RiderShell({super.key});
  @override
  State<RiderShell> createState() => _RiderShellState();
}

class _RiderShellState extends State<RiderShell> {
  int tab = 0;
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

  Future<void> goToggle() async {
    if (s.online) {
      final ok = await confirm(context, title: 'Go offline?', body: 'You will stop receiving new orders. Your earnings so far are safe.', yes: 'Go offline', image: Img.riderCoffee);
      if (!ok) return;
      s.toggle();
      if (mounted) toast(context, 'You are offline. Take a break ☕', icon: Icons.nightlight_round, color: Z.yellow);
    } else {
      s.toggle();
      setState(() => tab = 0);
      toast(context, "You're online — finding orders nearby", icon: Icons.bolt_rounded, color: Z.yellow);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: tab == 0,
      onPopInvokedWithResult: (did, _) {
        if (!did) setState(() => tab = 0);
      },
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(index: tab, children: [
          HomeTab(active: tab == 0, onTab: (i) => setState(() => tab = i)),
          const EarningsTab(),
          const TripsTab(),
          const ProfileTab(),
        ]),
        bottomNavigationBar: ArcDock(index: tab, online: s.online, onTap: (i) => setState(() => tab = i), onGo: goToggle),
      ),
    );
  }
}
