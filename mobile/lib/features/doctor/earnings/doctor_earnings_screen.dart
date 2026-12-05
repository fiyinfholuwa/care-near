import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import 'payout_sheet.dart';

/// DR-S3: transparent earnings and fast payouts.
class DoctorEarningsScreen extends StatelessWidget {
  const DoctorEarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final practice = context.read<AppDependencies>().practice;
    return Scaffold(
      appBar: AppBar(title: const Text('Earnings')),
      body: AsyncView<EarningsSummary>(
        load: practice.earnings,
        loading: const SkeletonList(count: 4, height: 120),
        builder: (context, e, reload) => RefreshIndicator(
          onRefresh: () async => reload(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              _BalanceCard(
                summary: e,
                onPayout: () async {
                  final payout = await showPayoutSheet(context, summary: e);
                  if (payout != null) reload();
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _Tile('Today', e.todayNet)),
                  const SizedBox(width: 10),
                  Expanded(child: _Tile('This week', e.weekNet)),
                  const SizedBox(width: 10),
                  Expanded(child: _Tile('30 days', e.monthNet)),
                ],
              ),
              const SizedBox(height: 16),
              _WeekChart(e.weeklySeries),
              const SizedBox(height: 24),
              const SectionHeader('Per consult'),
              for (final entry in e.entries.take(10))
                Padding(padding: const EdgeInsets.only(bottom: 8), child: _EntryTile(entry)),
              const SizedBox(height: 16),
              const SectionHeader('Payouts'),
              if (e.payouts.isEmpty)
                const AppCard(child: Text('No payouts yet.'))
              else
                for (final p in e.payouts) Padding(padding: const EdgeInsets.only(bottom: 8), child: _PayoutTile(p)),
            ],
          ),
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.summary, required this.onPayout});
  final EarningsSummary summary;
  final VoidCallback onPayout;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(gradient: AppColors.heroGradient, borderRadius: BorderRadius.circular(22)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Available for payout', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 4),
            Text(Fmt.money(summary.availableBalance),
                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -.5)),
            const SizedBox(height: 4),
            Text('Minimum payout ${Fmt.money(summary.minPayout)} · arrives within 72 hours',
                style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.primaryDark),
              onPressed: summary.availableBalance >= summary.minPayout ? onPayout : null,
              icon: const Icon(Icons.account_balance_rounded),
              label: const Text('Request payout'),
            ),
          ],
        ),
      );
}

class _Tile extends StatelessWidget {
  const _Tile(this.label, this.amount);
  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            FittedBox(child: Text(Fmt.money(amount), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink))),
          ],
        ),
      );
}

class _WeekChart extends StatelessWidget {
  const _WeekChart(this.series);
  final List<int> series;

  @override
  Widget build(BuildContext context) {
    final max = math.max(1, series.fold<int>(0, math.max));
    final now = DateTime.now();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Last 7 days (net)', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < series.length; i++)
                  Expanded(
                    child: Tooltip(
                      message: Fmt.money(series[i]),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: series[i] / max),
                            duration: Duration(milliseconds: 500 + i * 60),
                            curve: Curves.easeOutCubic,
                            builder: (_, v, _) => Container(
                              height: math.max(4, 104 * v),
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                color: i == series.length - 1 ? AppColors.primary : AppColors.accent.withValues(alpha: .45),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            DateFormat('E').format(now.subtract(Duration(days: series.length - 1 - i))).substring(0, 2),
                            style: const TextStyle(fontSize: 11, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile(this.e);
  final EarningEntry e;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => showModalBottomSheet<void>(context: context, showDragHandle: true, builder: (_) => _BreakdownSheet(e)),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: AppColors.mint, child: Icon(e.channel.icon, color: AppColors.primary, size: 20)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.patientName, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
                  Text('Fee ${Fmt.money(e.fee)} · commission ${Fmt.money(e.commission)}', style: const TextStyle(fontSize: 12)),
                  Text(Fmt.dateTime(e.date), style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
                ],
              ),
            ),
            Text('+${Fmt.money(e.net)}', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.success)),
          ],
        ),
      );
}

class _BreakdownSheet extends StatelessWidget {
  const _BreakdownSheet(this.e);
  final EarningEntry e;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Consult with ${e.patientName}', style: Theme.of(context).textTheme.titleLarge),
            Text('${e.channel.label} · ${Fmt.dateTime(e.date)}'),
            const SizedBox(height: 20),
            _line('Consultation fee', Fmt.money(e.fee)),
            _line('Platform commission (${(e.commissionRate * 100).round()}%)', '− ${Fmt.money(e.commission)}', color: AppColors.coral),
            const Divider(height: 24),
            _line('Your earnings', Fmt.money(e.net), bold: true, color: AppColors.success),
            const SizedBox(height: 12),
            Text('Reference ${e.consultationId}', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ],
        ),
      );

  Widget _line(String k, String v, {bool bold = false, Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(k, style: TextStyle(color: AppColors.ink, fontWeight: bold ? FontWeight.w800 : FontWeight.w500))),
            Text(v, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w700, color: color ?? AppColors.ink, fontSize: bold ? 18 : 15)),
          ],
        ),
      );
}

class _PayoutTile extends StatelessWidget {
  const _PayoutTile(this.p);
  final Payout p;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (p.status) {
      PayoutStatus.requested => ('Requested', AppColors.info),
      PayoutStatus.processing => ('Processing', AppColors.amber),
      PayoutStatus.paid => ('Paid', AppColors.success),
      PayoutStatus.failed => ('Failed', AppColors.emergency),
    };
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const Icon(Icons.account_balance_rounded, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Fmt.money(p.amount), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                Text(
                  p.status == PayoutStatus.paid
                      ? '${p.bank ?? ''} · ${Fmt.date(p.requestedAt)}'
                      : 'Arrives by ${Fmt.dateTime(p.expectedBy)}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          Pill(label, color: color, dense: true),
        ],
      ),
    );
  }
}
