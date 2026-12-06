import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Zingo design system (Developed by Israr)
class Z {
  static const green = Color(0xFF16C172);
  static const greenDeep = Color(0xFF0B9A58);
  static const greenSoft = Color(0xFFE2F7EB);
  static const mint = Color(0xFFCFF3DE);
  static const lime = Color(0xFFB8F04A);
  static const yellow = Color(0xFFFFD23F);
  static const yellowDeep = Color(0xFFF2B705);
  static const yellowSoft = Color(0xFFFFF5CF);
  static const ink = Color(0xFF0E1B14);
  static const ink2 = Color(0xFF1B2C22);
  static const ink3 = Color(0xFF26382E);
  static const sub = Color(0xFF5B6B61);
  static const hint = Color(0xFF9AA79E);
  static const line = Color(0xFFE3EAE1);
  static const bg = Color(0xFFF6F8F1);
  static const card = Colors.white;
  static const red = Color(0xFFFF5A4E);
  static const redSoft = Color(0xFFFFE6E3);
  static const blue = Color(0xFF3D8BFF);
  static const blueSoft = Color(0xFFE4EEFF);
  static const orange = Color(0xFFFF9F2E);
  static const orangeSoft = Color(0xFFFFEEDB);

  static const grad = LinearGradient(colors: [Color(0xFF23D886), Color(0xFF0B9A58)], begin: Alignment.topLeft, end: Alignment.bottomRight);
  static const gradDark = LinearGradient(colors: [Color(0xFF1E3A2E), Color(0xFF0E1B14)], begin: Alignment.topLeft, end: Alignment.bottomRight);
  static const gradSun = LinearGradient(colors: [Color(0xFFFFE680), Color(0xFFFFC21A)], begin: Alignment.topLeft, end: Alignment.bottomRight);
  static const gradMint = LinearGradient(colors: [Color(0xFFEFFBF3), Color(0xFFD8F5E4)], begin: Alignment.topLeft, end: Alignment.bottomRight);

  static ThemeData theme() {
    final base = ThemeData(useMaterial3: true, brightness: Brightness.light, colorSchemeSeed: green, scaffoldBackgroundColor: bg, fontFamily: 'Inter');
    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
      splashFactory: InkSparkle.splashFactory,
      textSelectionTheme: const TextSelectionThemeData(cursorColor: green, selectionColor: Color(0x5516C172), selectionHandleColor: green),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating, backgroundColor: ink),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {TargetPlatform.android: CupertinoPageTransitionsBuilder(), TargetPlatform.iOS: CupertinoPageTransitionsBuilder()}),
    );
  }

  static List<BoxShadow> shadow([double o = .07, double blur = 24, double dy = 10]) => [BoxShadow(color: ink.withValues(alpha: o), blurRadius: blur, offset: Offset(0, dy))];
  static List<BoxShadow> glow(Color c, [double o = .35]) => [BoxShadow(color: c.withValues(alpha: o), blurRadius: 22, offset: const Offset(0, 10))];

  /// Headings: Inter Display (international, clean). Body: Inter.
  static TextStyle h(double size, {Color color = ink, FontWeight w = FontWeight.w700}) => TextStyle(
        fontFamily: size >= 17 ? 'InterDisplay' : 'Inter',
        fontSize: size,
        fontWeight: w == FontWeight.w900 ? FontWeight.w800 : w,
        color: color,
        letterSpacing: size >= 22 ? -size * .025 : -size * .01,
        height: 1.15,
      );
  static TextStyle t(double size, {Color color = sub, FontWeight w = FontWeight.w400, double height = 1.4}) => TextStyle(fontFamily: 'Inter', fontSize: size, fontWeight: w, color: color, height: height, letterSpacing: -size * .004);

  static String money(num v) {
    final neg = v < 0;
    final s = v.abs().toStringAsFixed(2);
    final parts = s.split('.');
    final whole = parts[0];
    final b = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) b.write(',');
      b.write(whole[i]);
    }
    return '${neg ? '-' : ''}\$$b.${parts[1]}';
  }

  static String compact(num v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.toStringAsFixed(0);
  }
}

/// All image + video assets
class Img {
  static const _p = 'assets/images/';
  static const iconCustomer = '${_p}icon_customer.webp';
  static const iconRider = '${_p}icon_rider.webp';
  static const iconAdmin = '${_p}icon_admin.webp';
  static const hero = '${_p}hero_rider.webp';
  static const scooter = '${_p}scooter_top.webp';
  static const obOrder = '${_p}ob_order.webp';
  static const obFast = '${_p}ob_fast.webp';
  static const obPay = '${_p}ob_pay.webp';
  static const catBurger = '${_p}cat_burger.webp';
  static const catPizza = '${_p}cat_pizza.webp';
  static const catBiryani = '${_p}cat_biryani.webp';
  static const catSushi = '${_p}cat_sushi.webp';
  static const catRamen = '${_p}cat_ramen.webp';
  static const catChicken = '${_p}cat_chicken.webp';
  static const catSalad = '${_p}cat_salad.webp';
  static const catDonut = '${_p}cat_donut.webp';
  static const catShake = '${_p}cat_shake.webp';
  static const catIcecream = '${_p}cat_icecream.webp';
  static const dBurger = '${_p}d_burger.webp';
  static const dPizza = '${_p}d_pizza.webp';
  static const dBiryani = '${_p}d_biryani.webp';
  static const dSushi = '${_p}d_sushi.webp';
  static const dRamen = '${_p}d_ramen.webp';
  static const dSalad = '${_p}d_salad.webp';
  static const dChicken = '${_p}d_chicken.webp';
  static const dPasta = '${_p}d_pasta.webp';
  static const dTacos = '${_p}d_tacos.webp';
  static const dPancakes = '${_p}d_pancakes.webp';
  static const dLava = '${_p}d_lava.webp';
  static const dCoffee = '${_p}d_coffee.webp';
  static const pinRest = '${_p}pin_rest.webp';
  static const pinHome = '${_p}pin_home.webp';
  static const pinRider = '${_p}pin_rider.webp';
  static const pinPickup = '${_p}pin_pickup.webp';
  static const riderWave = '${_p}rider_wave.webp';
  static const riderCoffee = '${_p}rider_coffee.webp';
  static const riderThumb = '${_p}rider_thumb.webp';
  static const riderCheer = '${_p}rider_cheer.webp';
  static const rwCoins = '${_p}rw_coins.webp';
  static const rwWallet = '${_p}rw_wallet.webp';
  static const rwTrophy = '${_p}rw_trophy.webp';
  static const rwFire = '${_p}rw_fire.webp';
  static const rwMedal = '${_p}rw_medal.webp';
  static const rwGift = '${_p}rw_gift.webp';
  static const docId = '${_p}doc_id.webp';
  static const docLicense = '${_p}doc_license.webp';
  static const docReg = '${_p}doc_reg.webp';
  static const docSelfie = '${_p}doc_selfie.webp';
  static const docShield = '${_p}doc_shield.webp';
  static const adChart = '${_p}ad_chart.webp';
  static const adUsers = '${_p}ad_users.webp';
  static const adStore = '${_p}ad_store.webp';
  static const adHelmet = '${_p}ad_helmet.webp';
  static const adMoney = '${_p}ad_money.webp';
  static const adMega = '${_p}ad_mega.webp';
  static const adShield = '${_p}ad_shield.webp';
  static const adBell = '${_p}ad_bell.webp';
  static const adMap = '${_p}ad_map.webp';
  static const adGear = '${_p}ad_gear.webp';
  static const stEmpty = '${_p}st_empty.webp';
  static const stSuccess = '${_p}st_success.webp';
  static const stOffline = '${_p}st_offline.webp';
  static const stSearch = '${_p}st_search.webp';
  static const vSplash = 'assets/video/splash.mp4';
  static const vRide = 'assets/video/ride.mp4';
}

// ───────────────────────── navigation helpers ─────────────────────────
Route<T> zRoute<T>(Widget page) => PageRouteBuilder<T>(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 340),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, a, sec, child) {
        // native-feel: new page slides in from the right over a softly dimmed,
        // slightly parallaxed previous page (no see-through ghosting)
        final inC = CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
        final outC = CurvedAnimation(parent: sec, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
        return SlideTransition(
          position: Tween(begin: Offset.zero, end: const Offset(-.28, 0)).animate(outC),
          child: SlideTransition(
            position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(inC),
            child: DecoratedBox(
              decoration: BoxDecoration(color: Z.bg, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .12), blurRadius: 24, offset: const Offset(-6, 0))]),
              child: child,
            ),
          ),
        );
      },
    );

Future<T?> go<T>(BuildContext c, Widget page) => Navigator.of(c).push<T>(zRoute<T>(page));
void goReplace(BuildContext c, Widget page) => Navigator.of(c).pushReplacement(zRoute(page));
void goRoot(BuildContext c, Widget page) => Navigator.of(c).pushAndRemoveUntil(zRoute(page), (_) => false);

void toast(BuildContext context, String msg, {IconData icon = Icons.check_circle_rounded, Color color = Z.green}) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    duration: const Duration(milliseconds: 1800),
    backgroundColor: Z.ink,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
    content: Row(children: [
      Icon(icon, color: color, size: 20),
      const SizedBox(width: 10),
      Expanded(child: Text(msg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
    ]),
  ));
}

Future<T?> sheet<T>(BuildContext context, Widget child, {bool full = false}) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * (full ? .94 : .86)),
          decoration: const BoxDecoration(color: Z.bg, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
          child: SafeArea(
            top: false,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const SizedBox(height: 10),
              Container(width: 44, height: 5, decoration: BoxDecoration(color: Z.line, borderRadius: BorderRadius.circular(9))),
              Flexible(child: child),
            ]),
          ),
        ),
      ),
    );

Future<bool> confirm(BuildContext context, {required String title, required String body, String yes = 'Confirm', Color color = Z.red, String image = ''}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (image.isNotEmpty) Image.asset(image, height: 96),
          if (image.isNotEmpty) const SizedBox(height: 10),
          Text(title, textAlign: TextAlign.center, style: Z.h(20)),
          const SizedBox(height: 8),
          Text(body, textAlign: TextAlign.center, style: Z.t(14)),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: GhostBtn(label: 'Cancel', onTap: () => Navigator.pop(c, false))),
            const SizedBox(width: 10),
            Expanded(child: Btn(label: yes, small: true, color: color, onTap: () => Navigator.pop(c, true))),
          ]),
        ]),
      ),
    ),
  );
  return r ?? false;
}

// ───────────────────────── motion widgets ─────────────────────────
class Tap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLong;
  final double scale;
  const Tap({super.key, required this.child, this.onTap, this.onLong, this.scale = .95});
  @override
  State<Tap> createState() => _TapState();
}

class _TapState extends State<Tap> {
  bool down = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => down = true),
      onTapUp: (_) => setState(() => down = false),
      onTapCancel: () => setState(() => down = false),
      onLongPress: widget.onLong,
      onTap: widget.onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              widget.onTap!();
            },
      child: AnimatedScale(scale: down ? widget.scale : 1, duration: const Duration(milliseconds: 130), curve: Curves.easeOut, child: widget.child),
    );
  }
}

/// Fade + slide in after a delay
class Reveal extends StatefulWidget {
  final Widget child;
  final int delay;
  final double dy;
  final double dx;
  final double scale;
  const Reveal({super.key, required this.child, this.delay = 0, this.dy = 24, this.dx = 0, this.scale = 1});
  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) c.forward();
    });
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: c,
      child: widget.child,
      builder: (_, child) {
        final v = Curves.easeOutCubic.transform(c.value);
        final s = widget.scale + (1 - widget.scale) * Curves.easeOutBack.transform(c.value);
        return Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(widget.dx * (1 - v), widget.dy * (1 - v)), child: Transform.scale(scale: s, child: child)),
        );
      },
    );
  }
}

/// Gentle floating loop (for 3D images)
class Floaty extends StatefulWidget {
  final Widget child;
  final double amp;
  final int ms;
  final double rotate;
  const Floaty({super.key, required this.child, this.amp = 8, this.ms = 2600, this.rotate = 0});
  @override
  State<Floaty> createState() => _FloatyState();
}

class _FloatyState extends State<Floaty> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: Duration(milliseconds: widget.ms))..repeat(reverse: true);
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: c,
      child: widget.child,
      builder: (_, child) {
        final v = Curves.easeInOut.transform(c.value);
        return Transform.translate(offset: Offset(0, -widget.amp * v), child: Transform.rotate(angle: widget.rotate * (v - .5), child: child));
      },
    );
  }
}

/// Soft repeating pulse rings
class Pulse extends StatefulWidget {
  final Color color;
  final double size;
  final Widget? child;
  final int ms;
  const Pulse({super.key, required this.color, this.size = 80, this.child, this.ms = 1800});
  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: Duration(milliseconds: widget.ms))..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: c,
        builder: (_, __) => Stack(alignment: Alignment.center, children: [
          for (var k = 0; k < 2; k++)
            Builder(builder: (_) {
              final t = (c.value + k * .5) % 1.0;
              return Container(
                width: widget.size * (.35 + .65 * t),
                height: widget.size * (.35 + .65 * t),
                decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color.withValues(alpha: .32 * (1 - t))),
              );
            }),
          if (widget.child != null) widget.child!,
        ]),
      ),
    );
  }
}

/// Moving light sweep over a child (for buttons and cards)
class Shine extends StatefulWidget {
  final Widget child;
  final int ms;
  final double opacity;
  const Shine({super.key, required this.child, this.ms = 3200, this.opacity = .35});
  @override
  State<Shine> createState() => _ShineState();
}

class _ShineState extends State<Shine> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: Duration(milliseconds: widget.ms))..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      widget.child,
      Positioned.fill(
        child: IgnorePointer(
          child: AnimatedBuilder(
            animation: c,
            builder: (_, __) {
              final v = (c.value * 1.6).clamp(0.0, 1.0).toDouble();
              return Align(
                alignment: Alignment(-2.2 + 4.4 * v, 0),
                child: FractionallySizedBox(
                  widthFactor: .28,
                  heightFactor: 1,
                  child: Transform(
                    transform: Matrix4.skewX(-.35),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          Colors.white.withValues(alpha: 0),
                          Colors.white.withValues(alpha: widget.opacity),
                          Colors.white.withValues(alpha: 0),
                        ]),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ]);
  }
}

/// Number that counts up when shown
class CountUp extends StatelessWidget {
  final double value;
  final TextStyle style;
  final String prefix;
  final String suffix;
  final int decimals;
  final int ms;
  const CountUp({super.key, required this.value, required this.style, this.prefix = '', this.suffix = '', this.decimals = 0, this.ms = 1400});
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: Duration(milliseconds: ms),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) {
        String s;
        if (decimals == 0) {
          final n = v.round().toString();
          final b = StringBuffer();
          for (var i = 0; i < n.length; i++) {
            if (i > 0 && (n.length - i) % 3 == 0) b.write(',');
            b.write(n[i]);
          }
          s = b.toString();
        } else {
          s = v.toStringAsFixed(decimals);
        }
        return Text('$prefix$s$suffix', style: style);
      },
    );
  }
}

// ───────────────────────── buttons + basics ─────────────────────────
class Btn extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool small;
  final bool dark;
  final Color? color;
  final Widget? trailing;
  const Btn({super.key, required this.label, this.icon, this.onTap, this.small = false, this.dark = false, this.color, this.trailing});
  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(small ? 16 : 20);
    final Gradient g = color != null
        ? LinearGradient(colors: [color!, Color.lerp(color!, Colors.black, .18)!])
        : (dark ? Z.gradDark : Z.grad);
    final glowC = color ?? (dark ? Z.ink : Z.green);
    return Tap(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? .45 : 1,
        child: Container(
          height: small ? 48 : 58,
          decoration: BoxDecoration(gradient: g, borderRadius: r, boxShadow: Z.glow(glowC, .28)),
          child: ClipRRect(
            borderRadius: r,
            child: Shine(
              child: Center(
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (icon != null) ...[Icon(icon, color: Colors.white, size: small ? 18 : 20), const SizedBox(width: 8)],
                  Text(label, style: Z.h(small ? 14.5 : 16, color: Colors.white)),
                  if (trailing != null) ...[const SizedBox(width: 10), trailing!],
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GhostBtn extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Color color;
  final bool small;
  const GhostBtn({super.key, required this.label, this.icon, this.onTap, this.color = Z.ink, this.small = true});
  @override
  Widget build(BuildContext context) {
    return Tap(
      onTap: onTap,
      child: Container(
        height: small ? 48 : 58,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(small ? 16 : 20), border: Border.all(color: Z.line, width: 1.4)),
        child: Center(
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Icon(icon, color: color, size: 18), const SizedBox(width: 8)],
            Text(label, style: Z.h(14.5, color: color, w: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }
}

class CircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color bg;
  final Color fg;
  final double size;
  final int badge;
  const CircleBtn({super.key, required this.icon, this.onTap, this.bg = Colors.white, this.fg = Z.ink, this.size = 46, this.badge = 0});
  @override
  Widget build(BuildContext context) {
    return Tap(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(clipBehavior: Clip.none, children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle, boxShadow: bg == Colors.white ? Z.shadow(.06, 14, 5) : null),
            child: Icon(icon, color: fg, size: size * .46),
          ),
          if (badge > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                constraints: const BoxConstraints(minWidth: 19),
                decoration: BoxDecoration(color: Z.red, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white, width: 2)),
                child: Text('$badge', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
              ),
            ),
        ]),
      ),
    );
  }
}

class Box extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color color;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final BoxBorder? border;
  final List<BoxShadow>? shadow;
  const Box({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radius = 24, this.color = Colors.white, this.onTap, this.gradient, this.border, this.shadow});
  @override
  Widget build(BuildContext context) {
    final w = Container(
      padding: padding,
      decoration: BoxDecoration(color: gradient == null ? color : null, gradient: gradient, borderRadius: BorderRadius.circular(radius), border: border, boxShadow: shadow ?? Z.shadow(.05, 20, 8)),
      child: child,
    );
    return onTap == null ? w : Tap(onTap: onTap, scale: .97, child: w);
  }
}

class SectionHead extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final String? sub;
  const SectionHead(this.title, {super.key, this.action, this.onAction, this.sub});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: Z.h(19)),
            if (sub != null) Padding(padding: const EdgeInsets.only(top: 3), child: Text(sub!, style: Z.t(12.5))),
          ]),
        ),
        if (action != null)
          Tap(
            onTap: onAction,
            child: Row(children: [
              Text(action!, style: Z.h(13.5, color: Z.greenDeep, w: FontWeight.w700)),
              const Icon(Icons.chevron_right_rounded, color: Z.greenDeep, size: 18),
            ]),
          ),
      ]),
    );
  }
}

class ZChip extends StatelessWidget {
  final String label;
  final bool on;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color color;
  const ZChip(this.label, {super.key, this.on = false, this.onTap, this.icon, this.color = Z.ink});
  @override
  Widget build(BuildContext context) {
    return Tap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: on ? color : Colors.white,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: on ? color : Z.line),
          boxShadow: on ? Z.glow(color, .18) : null,
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 16, color: on ? Colors.white : Z.sub), const SizedBox(width: 6)],
          Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: on ? Colors.white : Z.ink)),
        ]),
      ),
    );
  }
}

class Tag extends StatelessWidget {
  final String text;
  final Color color;
  final Color bg;
  final IconData? icon;
  const Tag(this.text, {super.key, this.color = Z.greenDeep, this.bg = Z.greenSoft, this.icon});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(30)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 13, color: color), const SizedBox(width: 4)],
        Text(text, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: color)),
      ]),
    );
  }
}

class ZField extends StatelessWidget {
  final String hint;
  final IconData? icon;
  final TextEditingController? controller;
  final TextInputType? keyboard;
  final bool obscure;
  final Widget? suffix;
  final String? label;
  final int lines;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  const ZField({super.key, required this.hint, this.icon, this.controller, this.keyboard, this.obscure = false, this.suffix, this.label, this.lines = 1, this.onChanged, this.autofocus = false});
  @override
  Widget build(BuildContext context) {
    final f = Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: lines > 1 ? 10 : 2),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: Z.line, width: 1.3)),
      child: Row(crossAxisAlignment: lines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center, children: [
        if (icon != null) ...[Padding(padding: EdgeInsets.only(top: lines > 1 ? 12 : 0), child: Icon(icon, color: Z.hint, size: 20)), const SizedBox(width: 10)],
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: keyboard,
            obscureText: obscure,
            maxLines: lines,
            autofocus: autofocus,
            onChanged: onChanged,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Z.ink),
            decoration: InputDecoration(hintText: hint, hintStyle: const TextStyle(color: Z.hint, fontWeight: FontWeight.w500), border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 16)),
          ),
        ),
        if (suffix != null) suffix!,
      ]),
    );
    if (label == null) return f;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(left: 4, bottom: 8), child: Text(label!, style: Z.h(13.5, w: FontWeight.w700))),
      f,
    ]);
  }
}

class Stars extends StatelessWidget {
  final double rating;
  final double size;
  const Stars(this.rating, {super.key, this.size = 15});
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 1; i <= 5; i++)
        Icon(rating >= i ? Icons.star_rounded : (rating >= i - .5 ? Icons.star_half_rounded : Icons.star_outline_rounded), size: size, color: Z.yellowDeep),
    ]);
  }
}

class Avatar extends StatelessWidget {
  final String name;
  final double size;
  final Color color;
  final String? image;
  const Avatar(this.name, {super.key, this.size = 44, this.color = Z.green, this.image});
  @override
  Widget build(BuildContext context) {
    final parts = name.trim().split(' ');
    final ini = parts.length > 1 ? '${parts[0][0]}${parts[1][0]}' : name.substring(0, math.min(2, name.length));
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [color.withValues(alpha: .25), color.withValues(alpha: .12)]), border: Border.all(color: Colors.white, width: 2)),
      clipBehavior: Clip.antiAlias,
      child: image != null
          ? Padding(padding: EdgeInsets.all(size * .06), child: Image.asset(image!, fit: BoxFit.contain, alignment: Alignment.topCenter))
          : Center(child: Text(ini.toUpperCase(), style: TextStyle(fontSize: size * .36, fontWeight: FontWeight.w900, color: Color.lerp(color, Colors.black, .35)))),
    );
  }
}

class IconTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final Color? bg;
  const IconTile(this.icon, {super.key, this.color = Z.greenDeep, this.size = 42, this.bg});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg ?? color.withValues(alpha: .12), borderRadius: BorderRadius.circular(size * .34)),
      child: Icon(icon, color: color, size: size * .5),
    );
  }
}

/// Settings style row
class RowItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? sub;
  final Color color;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool last;
  const RowItem({super.key, required this.icon, required this.title, this.sub, this.color = Z.greenDeep, this.trailing, this.onTap, this.last = false});
  @override
  Widget build(BuildContext context) {
    return Tap(
      onTap: onTap,
      scale: .98,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: Z.line))),
        child: Row(children: [
          IconTile(icon, color: color, size: 40),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: Z.h(15, w: FontWeight.w700)),
              if (sub != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(sub!, style: Z.t(12.5))),
            ]),
          ),
          trailing ?? const Icon(Icons.chevron_right_rounded, color: Z.hint),
        ]),
      ),
    );
  }
}

class ZSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const ZSwitch(this.value, this.onChanged, {super.key});
  @override
  Widget build(BuildContext context) {
    return Tap(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        width: 50,
        height: 30,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: value ? Z.green : Z.line, borderRadius: BorderRadius.circular(30)),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(width: 24, height: 24, decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: Z.shadow(.15, 4, 2))),
        ),
      ),
    );
  }
}

class Stepper2 extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final bool dense;
  const Stepper2(this.value, this.onChanged, {super.key, this.dense = false});
  @override
  Widget build(BuildContext context) {
    final s = dense ? 30.0 : 38.0;
    Widget b(IconData i, VoidCallback f, bool filled) => Tap(
          onTap: f,
          child: Container(
            width: s,
            height: s,
            decoration: BoxDecoration(color: filled ? Z.green : Colors.white, borderRadius: BorderRadius.circular(s * .36), border: filled ? null : Border.all(color: Z.line)),
            child: Icon(i, size: s * .52, color: filled ? Colors.white : Z.ink),
          ),
        );
    return Row(mainAxisSize: MainAxisSize.min, children: [
      b(Icons.remove_rounded, () => onChanged(value - 1), false),
      SizedBox(
        width: dense ? 30 : 38,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
          child: Text('$value', key: ValueKey(value), textAlign: TextAlign.center, style: Z.h(dense ? 14 : 16)),
        ),
      ),
      b(Icons.add_rounded, () => onChanged(value + 1), true),
    ]);
  }
}

class EmptyState extends StatelessWidget {
  final String image;
  final String title;
  final String sub;
  final String? action;
  final VoidCallback? onAction;
  const EmptyState({super.key, required this.image, required this.title, required this.sub, this.action, this.onAction});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Reveal(scale: .6, child: Floaty(child: Image.asset(image, height: 170))),
          const SizedBox(height: 18),
          Reveal(delay: 120, child: Text(title, textAlign: TextAlign.center, style: Z.h(22))),
          const SizedBox(height: 8),
          Reveal(delay: 200, child: Text(sub, textAlign: TextAlign.center, style: Z.t(14.5))),
          if (action != null) ...[const SizedBox(height: 22), Reveal(delay: 280, child: SizedBox(width: 220, child: Btn(label: action!, small: true, onTap: onAction)))],
        ]),
      ),
    );
  }
}

class Dashed extends StatelessWidget {
  final Color color;
  const Dashed({super.key, this.color = Z.line});
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (_, b) {
      final n = (b.maxWidth / 9).floor();
      return Row(children: [for (var i = 0; i < n; i++) Container(width: 5, height: 1.4, margin: const EdgeInsets.only(right: 4), color: color)]);
    });
  }
}

/// Simple top bar used inside pushed pages
class TopBar extends StatelessWidget {
  final String title;
  final String? sub;
  final List<Widget> actions;
  final bool back;
  final Color fg;
  const TopBar(this.title, {super.key, this.sub, this.actions = const [], this.back = true, this.fg = Z.ink});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(children: [
        if (back) CircleBtn(icon: Icons.arrow_back_rounded, onTap: () => Navigator.maybePop(context), size: 44),
        if (back) const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.h(20, color: fg)),
            if (sub != null) Text(sub!, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.t(12.5, color: fg == Z.ink ? Z.sub : fg.withValues(alpha: .7))),
          ]),
        ),
        ...actions,
      ]),
    );
  }
}

/// Page scaffold with top bar + scroll body
class Page2 extends StatelessWidget {
  final String title;
  final String? sub;
  final List<Widget> children;
  final List<Widget> actions;
  final Widget? bottom;
  final EdgeInsets padding;
  const Page2({super.key, required this.title, this.sub, required this.children, this.actions = const [], this.bottom, this.padding = const EdgeInsets.fromLTRB(20, 6, 20, 30)});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          TopBar(title, sub: sub, actions: actions),
          Expanded(child: ListView(padding: padding, physics: const BouncingScrollPhysics(), children: children)),
        ]),
      ),
      bottomNavigationBar: bottom == null
          ? null
          : Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
              decoration: BoxDecoration(color: Colors.white, boxShadow: Z.shadow(.06, 20, -6)),
              child: bottom,
            ),
    );
  }
}

// ───────────────────────── effects ─────────────────────────
class Confetti extends StatefulWidget {
  final int count;
  final int ms;
  const Confetti({super.key, this.count = 90, this.ms = 3200});
  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: Duration(milliseconds: widget.ms))..forward();
  final rnd = math.Random(7);
  late final List<List<double>> parts = List.generate(widget.count, (_) => [rnd.nextDouble(), rnd.nextDouble() * -.4, rnd.nextDouble() * 2 - 1, .6 + rnd.nextDouble(), rnd.nextDouble() * 6, rnd.nextDouble() * 4]);
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(child: AnimatedBuilder(animation: c, builder: (_, __) => CustomPaint(painter: _ConfettiPainter(c.value, parts), size: Size.infinite)));
  }
}

class _ConfettiPainter extends CustomPainter {
  final double t;
  final List<List<double>> p;
  _ConfettiPainter(this.t, this.p);
  static const cols = [Z.green, Z.yellow, Z.red, Z.blue, Z.lime, Z.orange];
  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < p.length; i++) {
      final q = p[i];
      final x = size.width * q[0] + math.sin(t * 6 + q[4]) * 24 * q[2];
      final y = size.height * (q[1] + t * 1.25 * q[3]);
      if (y > size.height + 20) continue;
      final paint = Paint()..color = cols[i % cols.length].withValues(alpha: (1 - t * .6).clamp(0.0, 1.0).toDouble());
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * 8 * q[2] + q[5]);
      if (i % 3 == 0) {
        canvas.drawCircle(Offset.zero, 4, paint);
      } else {
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-5, -3, 10, 6), const Radius.circular(2)), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter o) => o.t != t;
}

/// Circular progress ring with child in the middle
class Ring extends StatelessWidget {
  final double progress;
  final double size;
  final double stroke;
  final Color color;
  final Color track;
  final Widget? child;
  const Ring({super.key, required this.progress, this.size = 80, this.stroke = 8, this.color = Z.green, this.track = Z.line, this.child});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(progress.clamp(0.0, 1.0).toDouble(), stroke, color, track),
        child: child == null ? null : Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double p, s;
  final Color c, tr;
  _RingPainter(this.p, this.s, this.c, this.tr);
  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(s / 2, s / 2, size.width - s, size.height - s);
    canvas.drawArc(r, 0, math.pi * 2, false, Paint()
      ..color = tr
      ..style = PaintingStyle.stroke
      ..strokeWidth = s);
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * p, false, Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s);
  }

  @override
  bool shouldRepaint(covariant _RingPainter o) => o.p != p || o.c != c;
}

/// Slide the thumb to the end to confirm
class SlideToAct extends StatefulWidget {
  final String label;
  final VoidCallback onDone;
  final Color color;
  final IconData icon;
  const SlideToAct({super.key, required this.label, required this.onDone, this.color = Z.green, this.icon = Icons.arrow_forward_rounded});
  @override
  State<SlideToAct> createState() => _SlideToActState();
}

class _SlideToActState extends State<SlideToAct> {
  double x = 0;
  bool done = false;
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (_, b) {
      const th = 54.0;
      final max = b.maxWidth - th - 8;
      final p = max <= 0 ? 0.0 : (x / max).clamp(0.0, 1.0).toDouble();
      return Container(
        height: 62,
        decoration: BoxDecoration(color: Z.ink, borderRadius: BorderRadius.circular(22), boxShadow: Z.shadow(.18, 18, 8)),
        child: Stack(alignment: Alignment.centerLeft, children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(width: x + th + 8, color: widget.color.withValues(alpha: .9)),
              ),
            ),
          ),
          Center(
            child: Opacity(
              opacity: (1 - p * 1.4).clamp(0.0, 1.0).toDouble(),
              child: Shine(opacity: .5, ms: 2200, child: Padding(padding: const EdgeInsets.only(left: 40), child: Text(widget.label, style: Z.h(15.5, color: Colors.white)))),
            ),
          ),
          Positioned(
            left: 4 + x,
            child: GestureDetector(
              onHorizontalDragUpdate: done ? null : (d) => setState(() => x = (x + d.delta.dx).clamp(0.0, max).toDouble()),
              onHorizontalDragEnd: done
                  ? null
                  : (_) {
                      if (x > max * .82) {
                        setState(() {
                          x = max;
                          done = true;
                        });
                        HapticFeedback.mediumImpact();
                        widget.onDone();
                      } else {
                        setState(() => x = 0);
                      }
                    },
              child: Container(
                width: th,
                height: th,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                child: Icon(done ? Icons.check_rounded : widget.icon, color: widget.color, size: 26),
              ),
            ),
          ),
        ]),
      );
    });
  }
}

// ───────────────────────── charts ─────────────────────────
class Bars extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final int highlight;
  final double height;
  final Color color;
  final Color dim;
  final String Function(double)? fmt;
  const Bars({super.key, required this.values, required this.labels, this.highlight = -1, this.height = 150, this.color = Z.green, this.dim = Z.mint, this.fmt});
  @override
  Widget build(BuildContext context) {
    final mx = values.fold<double>(0, (a, b) => math.max(a, b));
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (_, t, __) => SizedBox(
        height: height + 40,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                if (i == highlight)
                  Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(color: Z.ink, borderRadius: BorderRadius.circular(8)),
                    child: Text(fmt != null ? fmt!(values[i]) : values[i].toStringAsFixed(0), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                  ),
                Container(
                  height: mx == 0 ? 0 : (height - 24) * values[i] / mx * t + 4,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    gradient: i == highlight ? Z.grad : null,
                    color: i == highlight ? null : dim,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 8),
                Text(labels[i], style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: i == highlight ? Z.ink : Z.hint)),
              ]),
            ),
        ]),
      ),
    );
  }
}

class LineChart extends StatelessWidget {
  final List<double> values;
  final List<double>? compare;
  final double height;
  final Color color;
  const LineChart({super.key, required this.values, this.compare, this.height = 160, this.color = Z.green});
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1500),
      curve: Curves.easeInOutCubic,
      builder: (_, t, __) => SizedBox(height: height, width: double.infinity, child: CustomPaint(painter: _LinePainter(values, compare, t, color))),
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<double> v;
  final List<double>? cmp;
  final double t;
  final Color color;
  _LinePainter(this.v, this.cmp, this.t, this.color);
  Path _path(List<double> d, Size s, double mx, double mn) {
    final p = Path();
    for (var i = 0; i < d.length; i++) {
      final x = s.width * i / (d.length - 1);
      final y = s.height - 10 - (s.height - 20) * ((d[i] - mn) / (mx - mn == 0 ? 1 : mx - mn));
      if (i == 0) {
        p.moveTo(x, y);
      } else {
        final px = s.width * (i - 1) / (d.length - 1);
        final py = s.height - 10 - (s.height - 20) * ((d[i - 1] - mn) / (mx - mn == 0 ? 1 : mx - mn));
        p.cubicTo((px + x) / 2, py, (px + x) / 2, y, x, y);
      }
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final all = [...v, ...?cmp];
    final mx = all.reduce(math.max) * 1.08;
    final mn = all.reduce(math.min) * .85;
    for (var i = 0; i < 4; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), Paint()
        ..color = Z.line
        ..strokeWidth = 1);
    }
    if (cmp != null) {
      final pc = _path(cmp!, size, mx, mn);
      final m = pc.computeMetrics().first;
      canvas.drawPath(m.extractPath(0, m.length * t), Paint()
        ..color = Z.hint.withValues(alpha: .6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2);
    }
    final p = _path(v, size, mx, mn);
    final m = p.computeMetrics().first;
    final part = m.extractPath(0, m.length * t);
    final tan = m.getTangentForOffset(m.length * t);
    final fill = Path.from(part);
    if (tan != null) {
      fill.lineTo(tan.position.dx, size.height);
      fill.lineTo(0, size.height);
      fill.close();
      canvas.drawPath(fill, Paint()
        ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [color.withValues(alpha: .28), color.withValues(alpha: 0)]).createShader(Offset.zero & size));
    }
    canvas.drawPath(part, Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round);
    if (tan != null) {
      canvas.drawCircle(tan.position, 9, Paint()..color = color.withValues(alpha: .25));
      canvas.drawCircle(tan.position, 5, Paint()..color = Colors.white);
      canvas.drawCircle(tan.position, 3.4, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter o) => o.t != t;
}

/// Donut chart
class Donut extends StatelessWidget {
  final List<double> values;
  final List<Color> colors;
  final double size;
  final Widget? center;
  const Donut({super.key, required this.values, required this.colors, this.size = 140, this.center});
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1300),
      curve: Curves.easeOutCubic,
      builder: (_, t, __) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _DonutPainter(values, colors, t), child: center == null ? null : Center(child: center)),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<double> v;
  final List<Color> c;
  final double t;
  _DonutPainter(this.v, this.c, this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final total = v.fold<double>(0, (a, b) => a + b);
    var start = -math.pi / 2;
    final r = Rect.fromLTWH(12, 12, size.width - 24, size.height - 24);
    for (var i = 0; i < v.length; i++) {
      final sweep = math.pi * 2 * v[i] / total * t;
      canvas.drawArc(r, start + .03, math.max(0, sweep - .06), false, Paint()
        ..color = c[i % c.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..strokeCap = StrokeCap.round);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter o) => o.t != t;
}
