import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import '../widgets/facility_editors.dart';

/// Approved and published: listing performance and things to act on.
class LiveView extends StatelessWidget {
  const LiveView({super.key, required this.workspace, required this.onChanged});
  final FacilityWorkspace workspace;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    final f = workspace.facility!;
    final stats = workspace.stats;
    final plans = context.read<AppDependencies>().facilityOwner.plans;
    final plan = plans.where((p) => p.id == workspace.subscription?.planId).firstOrNull ?? plans.first;
    final compact = NumberFormat.compact();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _Header(facility: f, planName: plan.name),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (stats != null) ...[
                const SectionHeader('Last 14 days'),
                GridView.count(
                  padding: EdgeInsets.zero,
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.05,
                  children: [
                    _Kpi(icon: Icons.visibility_rounded, label: 'Profile views', value: compact.format(stats.views), color: AppColors.primary),
                    _Kpi(icon: Icons.call_rounded, label: 'Calls', value: compact.format(stats.calls), color: AppColors.info),
                    _Kpi(icon: Icons.directions_walk_rounded, label: 'Directions', value: compact.format(stats.directions), color: const Color(0xFF7C3AED)),
                    _Kpi(icon: Icons.bookmark_rounded, label: 'Saves', value: compact.format(stats.saves), color: AppColors.amber),
                    _Kpi(icon: Icons.receipt_long_rounded, label: 'Rx hand-offs', value: compact.format(stats.prescriptionHandoffs), color: AppColors.coral),
                    _Kpi(icon: Icons.search_rounded, label: 'In search', value: compact.format(stats.searchAppearances), color: AppColors.inkSoft),
                  ],
                ),
                const SizedBox(height: 18),
                AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const Text('Daily profile views', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                      const Spacer(),
                      Pill('${stats.dailyViews.last} today', dense: true),
                    ]),
                    const SizedBox(height: 14),
                    MiniBarChart(values: stats.dailyViews),
                  ]),
                ),
              ],
              if (workspace.openReports > 0) ...[
                const SizedBox(height: 14),
                InfoBanner(
                  icon: Icons.flag_rounded,
                  color: AppColors.coral,
                  text: '${workspace.openReports} patient report${workspace.openReports == 1 ? '' : 's'} say${workspace.openReports == 1 ? 's' : ''} your hours may be wrong. Check them to keep your Verified badge.',
                  action: TextButton(onPressed: () => context.go(Routes.facListing), child: const Text('Check')),
                ),
              ],
              const SizedBox(height: 20),
              const SectionHeader('Quick actions'),
              Row(children: [
                Expanded(child: _Action(icon: Icons.schedule_rounded, label: 'Edit hours', onTap: () => context.go(Routes.facListing))),
                const SizedBox(width: 10),
                Expanded(child: _Action(icon: Icons.reviews_rounded, label: 'Reviews', onTap: () => context.go(Routes.facReviews))),
                const SizedBox(width: 10),
                Expanded(
                  child: _Action(
                    icon: Icons.workspace_premium_rounded,
                    label: plan.id == 'premium' ? 'Your plan' : 'Upgrade',
                    onTap: () async {
                      await context.push(Routes.facPlans);
                      await onChanged();
                    },
                  ),
                ),
              ]),
              if (workspace.changeRequests.isNotEmpty) ...[
                const SizedBox(height: 22),
                const SectionHeader('Pending changes'),
                for (final c in workspace.changeRequests)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(children: [
                        const Icon(Icons.edit_note_rounded, color: AppColors.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(c.summary, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
                            Text('Sent ${Fmt.relative(c.submittedAt)}', style: const TextStyle(fontSize: 12)),
                          ]),
                        ),
                        Pill(c.status.label, color: c.status.color, dense: true),
                      ]),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.facility, required this.planName});
  final Facility facility;
  final String planName;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 230,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppImage(facility.photos.firstOrNull, fallbackIcon: facility.category.icon),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x660F172A), Color(0xE60F172A)],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Wrap(spacing: 8, runSpacing: 6, children: [
                    const Pill('Live on CareNear', filled: true, color: AppColors.success, icon: Icons.circle, dense: true),
                    Pill('$planName plan', filled: true, color: Colors.white24, icon: Icons.workspace_premium_rounded, dense: true),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Flexible(
                      child: Text(facility.name,
                          maxLines: 2, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, height: 1.15)),
                    ),
                    const SizedBox(width: 6),
                    if (facility.isVerified) const Icon(Icons.verified_rounded, color: AppColors.accent),
                  ]),
                  const SizedBox(height: 4),
                  Text('${facility.category.label} · ${facility.address}',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.star_rounded, color: AppColors.amber, size: 18),
                    const SizedBox(width: 3),
                    Text('${facility.rating.toStringAsFixed(1)} · ${facility.reviewCount} reviews',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Text('Verified ${Fmt.relative(facility.lastVerified)}', style: const TextStyle(color: Colors.white60, fontSize: 12)),
                  ]),
                ],
              ),
            ),
          ],
        ),
      );
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.icon, required this.label, required this.value, required this.color});
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 20),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.ink)),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5)),
          ],
        ),
      );
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.mint.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(children: [
              Icon(icon, color: AppColors.primaryDark),
              const SizedBox(height: 6),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AppColors.primaryDark)),
            ]),
          ),
        ),
      );
}
