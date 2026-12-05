import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

/// Consultations tab: start a consult, resume active ones, history with
/// follow-up windows.
class ConsultationsScreen extends StatelessWidget {
  const ConsultationsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Consultations')),
        body: AsyncView<List<Consultation>>(
          load: () => context.read<AppDependencies>().consultations.history(),
          loading: const SkeletonList(count: 4, height: 110),
          builder: (context, list, reload) => RefreshIndicator(
            onRefresh: () async => reload(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                _StartCard(onTap: () async {
                  await context.push(Routes.triage);
                  reload();
                }),
                const SizedBox(height: 20),
                if (list.isEmpty)
                  const EmptyState(icon: Icons.forum_outlined, title: 'No consultations yet', message: 'Your consult history and notes will appear here.')
                else ...[
                  const SectionHeader('History'),
                  for (final c in list)
                    Padding(padding: const EdgeInsets.only(bottom: 10), child: _ConsultTile(consult: c)),
                ],
              ],
            ),
          ),
        ),
      );
}

class _StartCard extends StatelessWidget {
  const _StartCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Material(
          color: AppColors.primary,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                Positioned(right: -30, top: -30, child: Container(width: 140, height: 140, decoration: const BoxDecoration(color: Colors.white10, shape: BoxShape.circle))),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(children: [
                    const Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Talk to a doctor now', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                        SizedBox(height: 4),
                        Text('Median wait under 5 minutes · chat, audio or video', style: TextStyle(color: Colors.white70)),
                      ]),
                    ),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_forward_rounded, color: AppColors.primary),
                    ),
                  ]),
                ),
              ],
            ),
          ),
        ),
      );
}

class _ConsultTile extends StatelessWidget {
  const _ConsultTile({required this.consult});
  final Consultation consult;

  @override
  Widget build(BuildContext context) {
    final c = consult;
    final active = c.status == ConsultationStatus.active;
    final (label, color) = switch (c.status) {
      ConsultationStatus.active => ('In progress', AppColors.amber),
      ConsultationStatus.completed => ('Completed', AppColors.success),
      ConsultationStatus.interrupted => ('Interrupted', AppColors.coral),
      ConsultationStatus.cancelled => ('Cancelled', AppColors.muted),
      ConsultationStatus.waiting => ('Waiting', AppColors.info),
    };
    return AppCard(
      onTap: () => context.push(active ? Routes.room(c.id) : Routes.summary(c.id)),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Avatar(name: c.doctor.name, url: c.doctor.photoUrl, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.doctor.name, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                Text('${c.channel.label} · ${Fmt.date(c.startedAt)}', style: const TextStyle(fontSize: 12.5)),
              ]),
            ),
            Pill(label, color: color, dense: true),
          ]),
          const SizedBox(height: 10),
          Text(c.reason, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.ink)),
          if (c.followUpOpen || c.prescriptionId != null) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 8, children: [
              if (c.followUpOpen) const Pill('Free follow-up open', icon: Icons.forum_rounded, dense: true),
              if (c.prescriptionId != null) const Pill('Prescription', icon: Icons.receipt_long_rounded, color: AppColors.info, dense: true),
              if (c.rating != null) Pill('${c.rating} ★', color: AppColors.amber, dense: true),
            ]),
          ],
        ],
      ),
    );
  }
}
