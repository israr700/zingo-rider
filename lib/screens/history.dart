import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../kit/zmap.dart';
import '../data.dart';
import 'misc.dart';

class TripsTab extends StatefulWidget {
  final bool standalone;
  const TripsTab({super.key, this.standalone = false});
  @override
  State<TripsTab> createState() => _TripsTabState();
}

class _TripsTabState extends State<TripsTab> {
  int filter = 0;
  String q = '';
  static const filters = ['All', 'Completed', 'Cancelled', 'Tipped'];

  List<Trip> get list => trips.where((t) {
        if (filter == 1 && t.cancelled) return false;
        if (filter == 2 && !t.cancelled) return false;
        if (filter == 3 && t.tip == 0) return false;
        if (q.isNotEmpty && !('${t.rest} ${t.customer} ${t.id} ${t.area}').toLowerCase().contains(q.toLowerCase())) return false;
        return true;
      }).toList();

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.of(context).padding;
    final l = list;
    final days = <String>[];
    for (final t in l) {
      if (!days.contains(t.date)) days.add(t.date);
    }
    final done = trips.where((t) => !t.cancelled);
    final body = ListView(
      padding: EdgeInsets.fromLTRB(18, widget.standalone ? 6 : pad.top + 12, 18, widget.standalone ? 30 : 130 + pad.bottom),
      physics: const BouncingScrollPhysics(),
      children: [
        if (!widget.standalone) ...[
          Text('My trips', style: Z.h(28, w: FontWeight.w900)),
          const SizedBox(height: 14),
        ],
        Row(children: [
          Expanded(child: _sum('${done.length}', 'Delivered', Icons.check_circle_rounded, Z.green)),
          const SizedBox(width: 10),
          Expanded(child: _sum('${done.fold<double>(0, (a, t) => a + t.km).toStringAsFixed(1)} km', 'Distance', Icons.route_rounded, Z.blue)),
          const SizedBox(width: 10),
          Expanded(child: _sum('98%', 'On time', Icons.timer_rounded, Z.orange)),
        ]),
        const SizedBox(height: 14),
        ZField(hint: 'Search order ID, restaurant, area…', icon: Icons.search_rounded, onChanged: (v) => setState(() => q = v)),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (var i = 0; i < filters.length; i++) Padding(padding: const EdgeInsets.only(right: 8), child: ZChip(filters[i], on: filter == i, onTap: () => setState(() => filter = i))),
          ]),
        ),
        if (l.isEmpty) const Padding(padding: EdgeInsets.only(top: 30), child: EmptyState(image: Img.stSearch, title: 'No trips found', sub: 'Try another filter or search term.')),
        for (final d in days) ...[
          Padding(
            padding: const EdgeInsets.only(top: 18, bottom: 10),
            child: Row(children: [
              Text(d, style: Z.h(17)),
              const Spacer(),
              Text(Z.money(l.where((t) => t.date == d && !t.cancelled).fold<double>(0, (a, t) => a + t.total)), style: Z.h(14, color: Z.greenDeep)),
            ]),
          ),
          for (final t in l.where((t) => t.date == d)) Reveal(child: Padding(padding: const EdgeInsets.only(bottom: 10), child: TripTile(t: t))),
        ],
      ],
    );
    if (!widget.standalone) return body;
    return Scaffold(body: SafeArea(child: Column(children: [const TopBar('Trip history'), Expanded(child: body)])));
  }

  Widget _sum(String v, String l, IconData i, Color c) => Box(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(i, color: c, size: 22),
          const SizedBox(height: 8),
          FittedBox(child: Text(v, style: Z.h(17))),
          Text(l, style: Z.t(11.5)),
        ]),
      );
}

class TripTile extends StatelessWidget {
  final Trip t;
  const TripTile({super.key, required this.t});
  @override
  Widget build(BuildContext context) {
    return Box(
      padding: const EdgeInsets.all(12),
      onTap: () => go(context, TripDetail(t: t)),
      child: Row(children: [
        Container(
          width: 56,
          height: 56,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(color: t.cancelled ? Z.redSoft : Z.yellowSoft, borderRadius: BorderRadius.circular(18)),
          child: Opacity(opacity: t.cancelled ? .5 : 1.0, child: Image.asset(t.restImg)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.rest, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.h(15)),
            const SizedBox(height: 2),
            Text('${t.time} · ${t.area} · ${t.km} km', maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.t(12.5)),
            const SizedBox(height: 5),
            t.cancelled
                ? const Tag('Cancelled by customer', color: Z.red, bg: Z.redSoft, icon: Icons.cancel_rounded)
                : Row(children: [
                    Stars(t.rating.toDouble(), size: 13),
                    if (t.tip > 0) ...[const SizedBox(width: 6), Tag('Tip ${Z.money(t.tip)}', icon: Icons.volunteer_activism_rounded)],
                  ]),
          ]),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(t.cancelled ? '\$0.00' : Z.money(t.total), style: Z.h(16, color: t.cancelled ? Z.hint : Z.ink)),
          const SizedBox(height: 4),
          const Icon(Icons.chevron_right_rounded, color: Z.hint),
        ]),
      ]),
    );
  }
}

class TripDetail extends StatelessWidget {
  final Trip t;
  const TripDetail({super.key, required this.t});

  Widget line(String a, String b, {Color? c, bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Text(a, style: bold ? Z.h(15.5) : Z.t(14)),
          const Spacer(),
          Text(b, style: bold ? Z.h(17, color: Z.greenDeep) : Z.h(14, color: c ?? Z.ink, w: FontWeight.w700)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final base = t.pay * .62, dist = t.pay - base;
    return Page2(
      title: 'Trip ${t.id}',
      sub: '${t.date} · ${t.time}',
      actions: [CircleBtn(icon: Icons.share_rounded, onTap: () => toast(context, 'Trip summary shared', icon: Icons.share_rounded))],
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: SizedBox(height: 210, child: LiveMap(progress: 1.0, riding: !t.cancelled, path: CityMap.route())),
        ),
        const SizedBox(height: 14),
        Box(
          child: Column(children: [
            _stop(Icons.storefront_rounded, Z.green, t.rest, 'Picked up ${t.time}'),
            Padding(padding: const EdgeInsets.only(left: 19), child: Align(alignment: Alignment.centerLeft, child: Container(width: 2, height: 22, color: Z.line))),
            _stop(Icons.home_rounded, t.cancelled ? Z.red : Z.yellowDeep, '${t.customer} · ${t.area}', t.cancelled ? 'Order cancelled before pickup' : 'Delivered in ${t.mins} min'),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _mini(Icons.route_rounded, '${t.km} km', 'Distance')),
          const SizedBox(width: 10),
          Expanded(child: _mini(Icons.timer_rounded, '${t.mins} min', 'Duration')),
          const SizedBox(width: 10),
          Expanded(child: _mini(Icons.star_rounded, t.cancelled ? '—' : '${t.rating}.0', 'Rating')),
        ]),
        const SizedBox(height: 14),
        Box(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Earnings breakdown', style: Z.h(16)),
            const SizedBox(height: 8),
            if (t.cancelled) ...[
              line('Cancellation fee', '\$0.00', c: Z.hint),
              Text('No pickup was made, so this trip is not paid.', style: Z.t(12.5)),
            ] else ...[
              line('Base fare', Z.money(base)),
              line('Distance (${t.km} km)', Z.money(dist)),
              line('Customer tip', '+${Z.money(t.tip)}', c: Z.greenDeep),
              const Divider(height: 18),
              line('Total', Z.money(t.total), bold: true),
            ],
          ]),
        ),
        const SizedBox(height: 14),
        Box(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            RowItem(icon: Icons.receipt_long_rounded, title: 'Order items', sub: '3 items · Paid online', color: Z.blue, onTap: () => toast(context, 'Items: burger, fries, 2 drinks')),
            RowItem(icon: Icons.report_problem_rounded, title: 'Report a pay issue', sub: 'Missing tip or wrong fare', color: Z.orange, onTap: () => go(context, const RiderChat(name: 'Zingo Support'))),
            RowItem(icon: Icons.inventory_2_rounded, title: 'Lost & found', sub: 'Customer left something?', color: Z.greenDeep, last: true, onTap: () => go(context, const RiderChat(name: 'Zingo Support'))),
          ]),
        ),
      ],
    );
  }

  Widget _stop(IconData i, Color c, String t, String s) => Row(children: [
        IconTile(i, color: c, size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t, style: Z.h(14.5)),
            Text(s, style: Z.t(12.5)),
          ]),
        ),
      ]);

  Widget _mini(IconData i, String v, String l) => Box(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Icon(i, color: Z.yellowDeep),
          const SizedBox(height: 6),
          Text(v, style: Z.h(15)),
          Text(l, style: Z.t(11.5)),
        ]),
      );
}
