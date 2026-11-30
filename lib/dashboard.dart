import 'profile.dart' show showCard;
import 'referrals.dart' show showReferrals;
import 'quick_send.dart';
import 'send_money.dart';
import 'cashout.dart';
import 'fdr.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'models.dart';
import 'state.dart';
import 'ui.dart';
import 'dialogs.dart';

class HomeScreen extends StatefulWidget {
  final ToriState state;
  const HomeScreen({super.key, required this.state});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool revealed = false;
  Timer? timer;
  ToriState get s => widget.state;
  Palette get p => Palette(s.dark);
  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void accounts(AccountCategory filter) {
    s.accountFilter = filter;
    s.navigate(AppNavTab.ACCOUNTS);
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 230,
            child: CustomPaint(painter: HomeWash(s.dark))),
        SafeArea(
            bottom: false,
            child: SingleChildScrollView(
                child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 140),
                    child: Column(children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF0F766E),
                              Color(0xFF0891B2),
                              Color(0xFF4F46E5)
                            ],
                          ),
                          borderRadius: BorderRadius.circular(26),
                          boxShadow: [
                            BoxShadow(
                                color: const Color(0xFF0891B2)
                                    .withValues(alpha: .22),
                                blurRadius: 22,
                                offset: const Offset(0, 9))
                          ],
                        ),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              text('TORI MEMBER',
                                  size: 10,
                                  color: Colors.white.withValues(alpha: .8),
                                  spacing: 2),
                              gap(12),
                              SizedBox(
                                  height: 56,
                                  child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Row(children: [
                                        Container(
                                            width: 54,
                                            height: 54,
                                            padding: const EdgeInsets.all(3),
                                            decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                    color:
                                                        const Color(0xFF0891B2),
                                                    width: 2)),
                                            child: CircleAvatar(
                                                backgroundColor:
                                                    const Color(0xFF0891B2),
                                                child: text(
                                                    s.profile.fullName.isEmpty
                                                        ? 'T'
                                                        : s.profile.fullName[0],
                                                    size: 20,
                                                    color: Colors.white))),
                                        hgap(12),
                                        Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(children: [
                                                text(s.profile.fullName,
                                                    size: 16,
                                                    color: Colors.white,
                                                    family: 'PlusJakartaSans'),
                                                hgap(4),
                                                if (s.profile.isVerified)
                                                  const Icon(Icons.verified,
                                                      size: 16,
                                                      color: Color(0xFF3B82F6))
                                              ]),
                                              gap(2),
                                              InkWell(
                                                  onTap: () {
                                                    timer?.cancel();
                                                    setState(() =>
                                                        revealed = !revealed);
                                                    if (revealed)
                                                      timer = Timer(
                                                          const Duration(
                                                              milliseconds:
                                                                  3500), () {
                                                        if (mounted)
                                                          setState(() =>
                                                              revealed = false);
                                                      });
                                                  },
                                                  child: Container(
                                                      width: 160,
                                                      height: 28,
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 10),
                                                      decoration: BoxDecoration(
                                                          color: p.surface,
                                                          border: Border.all(
                                                              color: p.border),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      100)),
                                                      child: Row(children: [
                                                        CircleAvatar(
                                                            radius: 9,
                                                            backgroundColor:
                                                                const Color(
                                                                    0xFF0891B2),
                                                            child: text('৳',
                                                                size: 11,
                                                                color: Colors
                                                                    .white)),
                                                        hgap(6),
                                                        Expanded(
                                                          child:
                                                              AnimatedSwitcher(
                                                            duration:
                                                                const Duration(
                                                                    milliseconds:
                                                                        300),
                                                            child: SizedBox(
                                                              key: ValueKey<
                                                                      bool>(
                                                                  revealed),
                                                              width: double
                                                                  .infinity,
                                                              child: FittedBox(
                                                                fit: BoxFit
                                                                    .scaleDown,
                                                                alignment: Alignment
                                                                    .centerLeft,
                                                                child: text(
                                                                    revealed
                                                                        ? (s
                                                                                .dashboardBalanceLoaded
                                                                            ? s.money(s
                                                                                .balance)
                                                                            : s
                                                                                    .dashboardLoading
                                                                                ? s.tr('Loading…',
                                                                                    'লোড হচ্ছে…')
                                                                                : s.tr('Unavailable',
                                                                                    'পাওয়া যায়নি'))
                                                                        : s.tr(
                                                                            'Tap for Balance',
                                                                            'ব্যালেন্স দেখুন'),
                                                                    size: 12,
                                                                    color:
                                                                        p.ink,
                                                                    weight:
                                                                        FontWeight
                                                                            .w600),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ])))
                                            ]),
                                        hgap(14),
                                        Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 8),
                                            decoration: BoxDecoration(
                                                color: p.surface,
                                                borderRadius:
                                                    BorderRadius.circular(30)),
                                            child: Row(children: [
                                              const Icon(Icons.stars,
                                                  color: Color(0xFFF59E0B),
                                                  size: 16),
                                              hgap(4),
                                              text(
                                                  NumberFormat('#,##0.######')
                                                      .format(s.profile
                                                          .rewardPoints),
                                                  size: 12,
                                                  color: p.ink)
                                            ])),
                                        hgap(),
                                        roundIcon(
                                            s.dark
                                                ? Icons.light_mode
                                                : Icons.dark_mode,
                                            p,
                                            onTap: s.toggleTheme)
                                      ])))
                            ]),
                      ),
                      gap(20),
                      LayoutBuilder(builder: (context, constraints) {
                        final columns = constraints.maxWidth < 330 ? 2 : 3;
                        final scaler = MediaQuery.textScalerOf(context);
                        final labels = [
                          s.isAgent
                              ? s.tr('Member Cash-in', 'মেম্বার ক্যাশ ইন')
                              : s.tr('Send Money', 'সেন্ড মানি'),
                          if (!s.isAgent)
                            s.tr('Agent Cash-out', 'এজেন্ট ক্যাশ আউট'),
                          s.tr('Branch Cash-out', 'ব্রাঞ্চ ক্যাশ আউট'),
                          s.tr('My Card', 'আমার কার্ড'),
                          s.tr('Passbook', 'পাসবুক'),
                          s.tr('Statement', 'স্টেটমেন্ট'),
                          s.tr('Referral Points', 'রেফারেল পয়েন্ট'),
                          s.tr('FDR', 'এফডিআর'),
                        ];
                        final actions = <VoidCallback>[
                          () => s.isAgent
                              ? showAgentMoney(context, s, 'agent_cashin')
                              : showSendMoney(context, s),
                          if (!s.isAgent)
                            () => showAgentMoney(context, s, 'agent_cashout'),
                          () => showCashout(context, s),
                          () => showCard(context, s),
                          () => showStatement(context, s),
                          () => showStatement(context, s),
                          () => showReferrals(context, s),
                          () => showFdr(context, s),
                        ];
                        final cardWidth =
                            (constraints.maxWidth - (columns - 1) * 12) /
                                columns;
                        final labelHeight =
                            labels.fold<double>(0, (height, label) {
                          final painter = TextPainter(
                              text: TextSpan(
                                  text: label,
                                  style: font(13,
                                          color: p.ink, weight: FontWeight.w600)
                                      .copyWith(height: 1.35)),
                              textDirection: Directionality.of(context),
                              textScaler: scaler,
                              maxLines: 3)
                            ..layout(maxWidth: cardWidth - 24);
                          return painter.height > height
                              ? painter.height
                              : height;
                        });
                        final cardHeight = (40 + 10 + labelHeight + 36)
                            .clamp(118.0, double.infinity);
                        return GridView.builder(
                          key: const Key('home-service-grid'),
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          itemCount: labels.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  mainAxisExtent: cardHeight),
                          itemBuilder: (_, i) => ServiceTile(
                              label: labels[i],
                              icon: [
                                Icons.send_outlined,
                                if (!s.isAgent) Icons.point_of_sale_outlined,
                                Icons.qr_code_scanner,
                                Icons.credit_card_outlined,
                                Icons.description_outlined,
                                Icons.receipt_long_outlined,
                                Icons.stars_outlined,
                                Icons.account_balance_outlined
                              ][i],
                              color: [
                                const Color(0xFF2563EB),
                                if (!s.isAgent) const Color(0xFFEA580C),
                                const Color(0xFF7C3AED),
                                const Color(0xFF0891B2),
                                const Color(0xFF0D9488),
                                const Color(0xFF4F46E5),
                                const Color(0xFFDB2777),
                                const Color(0xFF059669),
                              ][i],
                              p: p,
                              onTap: actions[i]),
                        );
                      }),
                      gap(20),
                      if (!s.isAgent) QuickSendPanel(state: s),
                      CashFlowCard(
                          state: s,
                          onSeeAll: () => s.navigate(AppNavTab.PAYMENTS)),
                      gap(14),
                      Row(children: [
                        for (final label in [
                          s.tr('My Offer', 'মাই অফার'),
                          s.tr('Coupon', 'কুপন'),
                          s.tr('Reward', 'রিওয়ার্ড')
                        ])
                          Expanded(
                              child: Container(
                                  height: 38,
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 5),
                                  decoration: BoxDecoration(
                                      color: p.raised,
                                      border: Border.all(color: p.border),
                                      borderRadius: BorderRadius.circular(19)),
                                  child: Center(
                                      child: text(label,
                                          size: 10, color: p.muted))))
                      ]),
                      gap(14),
                      sectionTitle(
                          s.tr('Recent Transactions', 'সাম্প্রতিক লেনদেন'), p,
                          action: s.tr('View All', 'সব দেখুন'),
                          onAction: () => showStatement(context, s)),
                      gap(10),
                      Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed:
                                s.dashboardLoading ? null : s.loadDashboardData,
                            icon: const Icon(Icons.refresh, size: 18),
                            label: Text(s.tr('Refresh', 'রিফ্রেশ')),
                          )),
                      if (s.dashboardLoading) const LinearProgressIndicator(),
                      if (s.dashboardError != null)
                        text(s.dashboardError!, color: p.error),
                      if (s.transactions.isEmpty &&
                          !s.dashboardLoading &&
                          s.dashboardError == null)
                        text(
                            s.tr('No transactions yet.',
                                'এখনও কোনো লেনদেন নেই।'),
                            color: p.muted),
                      for (final t in s.transactions.take(3))
                        TransactionRow(
                            transaction: t,
                            state: s,
                            onTap: () => showReceipt(context, s, t)),
                      gap(20)
                    ]))))
      ]);
  Widget story(String tag, String title, String subtitle, String cta,
          Color color, VoidCallback onTap) =>
      Container(
          width: 210,
          margin: const EdgeInsets.only(right: 12),
          child: panel(
              p,
              stack([
                pill(tag, color),
                text(title, size: 14, color: p.ink),
                text(subtitle, size: 11, color: p.muted),
                link(cta, onTap, color: color)
              ], spacing: 10),
              radius: 18));
}

class ServiceTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Palette p;
  final VoidCallback onTap;
  final bool enabled;
  const ServiceTile(
      {super.key,
      required this.label,
      required this.icon,
      required this.color,
      required this.p,
      required this.onTap,
      this.enabled = true});
  @override
  Widget build(BuildContext context) => Opacity(
      opacity: enabled ? 1 : .4,
      child: Container(
        decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.alphaBlend(color.withValues(alpha: .035), p.surface),
                  Color.alphaBlend(
                      color.withValues(alpha: p.dark ? .18 : .12), p.surface)
                ]),
            border: Border.all(color: color.withValues(alpha: .18)),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(
                      alpha: Theme.of(context).brightness == Brightness.dark
                          ? .18
                          : .07),
                  blurRadius: 12,
                  offset: const Offset(0, 4))
            ]),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
              onTap: enabled ? onTap : null,
              child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                                color:
                                    color.withValues(alpha: p.dark ? .22 : .13),
                                borderRadius: BorderRadius.circular(13)),
                            child: Icon(icon, color: color, size: 25)),
                        const SizedBox(height: 10),
                        Text(label,
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style:
                                font(13, color: p.ink, weight: FontWeight.w600)
                                    .copyWith(height: 1.35)),
                      ]))),
        ),
      ));
}

class CashFlowCard extends StatelessWidget {
  final ToriState state;
  final VoidCallback? onSeeAll;
  const CashFlowCard({super.key, required this.state, this.onSeeAll});
  @override
  Widget build(BuildContext context) {
    final s = state, p = Palette(s.dark), idx = s.timeframe;
    final flow = s.cashFlows[['day', 'week', 'month', 'year'][idx]] as Map?;
    final inflow = (flow?['inflow'] as List? ?? [])
        .map((v) => (v as num).toDouble())
        .toList();
    final outflow = (flow?['outflow'] as List? ?? [])
        .map((v) => (v as num).toDouble())
        .toList();
    final labels = (flow?['labels'] as List? ?? []).map((v) => '$v').toList();
    final change = (flow?['change_percent'] as num?)?.toDouble();
    final comparison = [
      s.tr('vs yesterday', 'গতকালের তুলনায়'),
      s.tr('vs last week', 'গত সপ্তাহের তুলনায়'),
      s.tr('vs last month', 'গত মাসের তুলনায়'),
      s.tr('vs last year', 'গত বছরের তুলনায়')
    ][idx];
    return panel(
        p,
        stack([
          sectionTitle(s.tr('Cash Flow Summary', 'ক্যাশ ফ্লো সামারি'), p,
              action: s.tr('See All >', 'সব দেখুন >'), onAction: onSeeAll),
          text(s.tr('Inflow vs Outflow River Chart', 'আয় ও ব্যয়ের প্রবাহ'),
              size: 11, color: p.muted),
          tabs([
            s.tr('Day', 'দিন'),
            s.tr('Week', 'সপ্তাহ'),
            s.tr('Month', 'মাস'),
            s.tr('Year', 'বছর')
          ], idx, (v) {
            s.timeframe = v;
            s.changed();
          }, p),
          Wrap(alignment: WrapAlignment.spaceBetween, runSpacing: 8, children: [
            stack([
              text(s.tr('Net Spending', 'মোট ব্যয়'), size: 11, color: p.muted),
              text(
                  flow == null
                      ? '—'
                      : s.money((flow['total_outflow'] as num).toDouble()),
                  size: 20,
                  color: p.ink)
            ], spacing: 4),
            if (change != null)
              pill(
                  '${change < 0 ? '▼' : change > 0 ? '▲' : '•'} ${change.abs().toStringAsFixed(1)}% $comparison',
                  change <= 0 ? p.primary : p.error,
                  size: 10)
          ]),
          if (flow == null)
            text(
                s.dashboardLoading
                    ? s.tr('Loading…', 'লোড হচ্ছে…')
                    : s.tr('Cash flow data unavailable',
                        'ক্যাশ ফ্লোর তথ্য পাওয়া যায়নি'),
                color: p.muted)
          else ...[
            Wrap(spacing: 16, runSpacing: 6, children: [
              text(
                  '● ${s.tr('Inflow', 'জমা')}: ${s.money((flow['total_inflow'] as num).toDouble())}',
                  size: 11,
                  color: p.primary),
              text(
                  '● ${s.tr('Outflow', 'উত্তোলন')}: ${s.money((flow['total_outflow'] as num).toDouble())}',
                  size: 11,
                  color: const Color(0xFFFB7185)),
            ]),
            SizedBox(
                height: 140,
                width: double.infinity,
                child: CustomPaint(painter: RiverChart(inflow, outflow, p))),
            Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: labels
                    .map((v) => Expanded(
                        child: text(v,
                            size: 10,
                            color: p.muted,
                            align: TextAlign.center,
                            lines: 1)))
                    .toList()),
          ]
        ], spacing: 12),
        radius: 22,
        padding: 18);
  }
}

class RiverChart extends CustomPainter {
  final List<double> inflow, outflow;
  final Palette p;
  RiverChart(this.inflow, this.outflow, this.p);
  @override
  void paint(Canvas c, Size s) {
    for (int i = 0; i < 4; i++)
      c.drawLine(
          Offset(0, s.height * i / 3),
          Offset(s.width, s.height * i / 3),
          Paint()
            ..color = p.border
            ..strokeWidth = .5);
    final maximum =
        [...inflow, ...outflow].fold<double>(0, (a, b) => a > b ? a : b);
    final scale = maximum > 0 ? maximum * 1.15 : 1.0;
    for (int series = 1; series >= 0; series--) {
      final values = series == 0 ? inflow : outflow;
      if (values.length < 2) continue;
      final path = Path();
      for (int i = 0; i < values.length; i++) {
        final x = s.width * i / (values.length - 1),
            y = s.height - values[i] / scale * s.height;
        if (i == 0)
          path.moveTo(x, y);
        else {
          final px = s.width * (i - 1) / (values.length - 1),
              py = s.height - values[i - 1] / scale * s.height;
          path.cubicTo((px + x) / 2, py, (px + x) / 2, y, x, y);
        }
      }
      final color =
          series == 0 ? const Color(0xFF0D9488) : const Color(0xFFFB7185);
      c.drawPath(
          Path.from(path)
            ..lineTo(s.width, s.height)
            ..lineTo(0, s.height)
            ..close(),
          Paint()
            ..shader = LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color.withValues(alpha: .3),
                  color.withValues(alpha: .02)
                ]).createShader(Offset.zero & s));
      c.drawPath(
          path,
          Paint()
            ..color = color
            ..strokeWidth = 2.5
            ..style = PaintingStyle.stroke);
    }
  }

  @override
  bool shouldRepaint(covariant RiverChart old) => true;
}

class TransactionRow extends StatelessWidget {
  final TransactionItem transaction;
  final ToriState state;
  final VoidCallback? onTap;
  const TransactionRow(
      {super.key, required this.transaction, required this.state, this.onTap});
  @override
  Widget build(BuildContext context) {
    final t = transaction, s = state, p = Palette(s.dark);
    final color = t.isCredit ? p.primary : p.error;
    return InkWell(
        onTap: onTap,
        child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(children: [
              Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      color: color.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(12)),
                  child: Icon(
                      switch (t.iconType) {
                        'agro' => Icons.agriculture,
                        'cart' => Icons.shopping_cart_outlined,
                        'installment' => Icons.receipt_long,
                        'profit' => Icons.savings_outlined,
                        _ => Icons.swap_horiz
                      },
                      color: color,
                      size: 20)),
              hgap(12),
              Expanded(
                  child: stack([
                text(s.bengali ? t.titleBn : t.titleEn,
                    size: 12, color: p.ink, lines: 1),
                text(s.bengali ? t.timeBn : t.timeEn,
                    size: 10, color: p.muted, lines: 1)
              ], spacing: 4)),
              hgap(6),
              stack([
                text(
                    s.hidden
                        ? '••••••'
                        : '${t.isCredit ? '+' : '−'} ${s.money(t.amount)}',
                    size: 12,
                    color: color),
                text(s.bengali ? t.statusBn : t.statusEn,
                    size: 9, color: p.muted)
              ], spacing: 4, align: CrossAxisAlignment.end)
            ])));
  }
}

class PromoCarousel extends StatefulWidget {
  final ToriState state;
  const PromoCarousel({super.key, required this.state});
  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> {
  int index = 0;
  final controller = PageController();
  Timer? timer;
  bool paused = false;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(milliseconds: 3500), (_) {
      if (!paused && controller.hasClients)
        controller.animateToPage((index + 1) % 3,
            duration: const Duration(milliseconds: 600),
            curve: Curves.fastOutSlowIn);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final items = [
      [
        s.tr('DPS SAVINGS', 'ডিপিএস সঞ্চয়'),
        s.tr('Enjoy up to 9.5% Profit on TORI DPS!',
            'TORI ডিপিএস-এ পাচ্ছেন ৯.৫% পর্যন্ত মুনাফা!'),
        s.tr('Open DPS', 'ডিপিএস খুলুন')
      ],
      [
        s.tr('CASHBACK OFFER', 'ক্যাশব্যাক অফার'),
        s.tr('Get ৳ 50 Cashback on first Bill Pay!',
            'প্রথম বিল পে-তে ৫০ টাকা নিশ্চিত ক্যাশব্যাক!'),
        s.tr('Pay Bill', 'বিল পে করুন')
      ],
      [
        s.tr('MICRO LOAN', 'ক্ষুদ্র ঋণ'),
        s.tr('Instant Loan up to ৳ 20,000 with low interest',
            'সহজ শর্তে ২০,০০০ টাকা পর্যন্ত ইনস্ট্যান্ট লোন!'),
        s.tr('Apply Now', 'আবেদন করুন')
      ]
    ];
    final colors = const [
      [Color(0xFF0F172A), Color(0xFF1E293B)],
      [Color(0xFF064E3B), Color(0xFF065F46)],
      [Color(0xFF4C0519), Color(0xFF881337)]
    ];
    return Column(children: [
      Listener(
          onPointerDown: (_) => paused = true,
          onPointerUp: (_) => paused = false,
          onPointerCancel: (_) => paused = false,
          child: SizedBox(
              height: 140,
              child: PageView(
                  controller: controller,
                  onPageChanged: (v) => setState(() => index = v),
                  children: [
                    for (int i = 0; i < 3; i++)
                      ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                              decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: colors[i])),
                              child: Stack(children: [
                                Positioned(
                                    right: -20,
                                    bottom: -20,
                                    child: Icon(
                                        [
                                          Icons.savings,
                                          Icons.trending_up,
                                          Icons.account_balance
                                        ][i],
                                        size: 160,
                                        color: Colors.white
                                            .withValues(alpha: .15))),
                                Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          pill(items[i][0], Colors.white,
                                              background: Colors.white
                                                  .withValues(alpha: .2)),
                                          FractionallySizedBox(
                                              widthFactor: .75,
                                              child: text(items[i][1],
                                                  size: 14,
                                                  color: Colors.white,
                                                  lines: 2)),
                                          Row(children: [
                                            text(items[i][2],
                                                size: 12, color: Colors.white),
                                            hgap(4),
                                            const Icon(Icons.arrow_forward,
                                                size: 16, color: Colors.white)
                                          ])
                                        ]))
                              ])))
                  ]))),
      gap(12),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (int i = 0; i < 3; i++)
          Container(
              width: i == index ? 18 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                  color: Palette(s.dark)
                      .primary
                      .withValues(alpha: i == index ? 1 : .2),
                  borderRadius: BorderRadius.circular(4)))
      ])
    ]);
  }
}

class HomeWash extends CustomPainter {
  final bool dark;
  HomeWash(this.dark);
  @override
  void paint(Canvas c, Size s) {
    final colors = dark
        ? const [Color(0xFF172554), Color(0xFF0F172A), Color(0x0005070D)]
        : const [Color(0xFFEDE9FE), Color(0xFFE0F2FE), Color(0x00F5F7FB)];
    c.drawRect(
        Offset.zero & s,
        Paint()
          ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: colors)
              .createShader(Offset.zero & s));
    c.save();
    c.translate(s.width - 76, 48);
    final hull = Path()
      ..moveTo(6, 39)
      ..cubicTo(18, 51, 42, 51, 54, 39)
      ..cubicTo(42, 43.2, 18, 43.2, 6, 39)
      ..close();
    c.drawPath(hull, Paint()..color = const Color(0x40F59E0B));
    c.drawPath(
        Path()
          ..moveTo(30, 15)
          ..cubicTo(40.8, 25.2, 39, 36, 30, 37.2)
          ..close(),
        Paint()..color = const Color(0x4DD97706));
    c.drawLine(
        const Offset(30, 13.2),
        const Offset(30, 39.6),
        Paint()
          ..color = const Color(0x40F59E0B)
          ..strokeWidth = 1.5);
    c.restore();
  }

  @override
  bool shouldRepaint(covariant HomeWash old) => dark != old.dark;
}
