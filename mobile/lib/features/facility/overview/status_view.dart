import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

/// Application in progress: status hero, timeline, SLA and reviewer notes.
class StatusView extends StatelessWidget {
  const StatusView({super.key, required this.application, required this.onChanged});
  final FacilityApplication application;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    final a = application;
    final s = a.status;
    final needsAction = s == ApplicationStatus.returned || s == ApplicationStatus.rejected || s == ApplicationStatus.draft;
    final isDemo = context.read<AppDependencies>().isDemo;
    return ListView(
      padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 12, 16, 24),
      children: [
        Text('Your application', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: s.color.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: s.color.withValues(alpha: .35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: s.color, shape: BoxShape.circle),
                  child: Icon(s.icon, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.label, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: s.color)),
                    Text(a.name.isEmpty ? 'Unnamed facility' : a.name, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
                    Text('${a.category.label} · ${a.kind == ApplicationKind.claim ? 'Claim' : 'New listing'}', style: const TextStyle(fontSize: 12.5)),
                  ]),
                ),
              ]),
              const SizedBox(height: 14),
              Text(switch (s) {
                ApplicationStatus.draft => 'You have not submitted yet. Your progress is saved.',
                ApplicationStatus.submitted || ApplicationStatus.underReview => a.reviewDueBy == null
                    ? 'A verification officer is checking your documents.'
                    : 'A verification officer is checking your documents. Decision due by ${Fmt.dateTime(a.reviewDueBy!)}.',
                ApplicationStatus.returned => 'Our team needs a few corrections before approving.',
                ApplicationStatus.rejected => 'We could not verify this facility. You can correct and resubmit.',
                ApplicationStatus.approved => 'Approved! Your listing is being published.',
              }, style: const TextStyle(color: AppColors.ink, height: 1.4)),
            ],
          ),
        ),
        if (a.reviewerNote != null && a.reviewerNote!.isNotEmpty && needsAction) ...[
          const SizedBox(height: 12),
          InfoBanner(
            icon: Icons.sticky_note_2_rounded,
            color: s == ApplicationStatus.rejected ? AppColors.emergency : AppColors.amber,
            text: 'Reviewer note: ${a.reviewerNote}',
          ),
        ],
        if (needsAction) ...[
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () async {
              await context.push(Routes.facOnboarding);
              await onChanged();
            },
            icon: Icon(s == ApplicationStatus.draft ? Icons.play_arrow_rounded : Icons.build_rounded),
            label: Text(s == ApplicationStatus.draft ? 'Continue application' : 'Fix and resubmit'),
          ),
        ],
        if (a.missingDocuments.isNotEmpty && s == ApplicationStatus.draft) ...[
          const SizedBox(height: 10),
          Text('Still needed: ${a.missingDocuments.map((d) => d.label).join(', ')}', style: const TextStyle(fontSize: 12.5)),
        ],
        if (a.history.isNotEmpty) ...[
          const SizedBox(height: 24),
          const SectionHeader('Timeline'),
          for (var i = a.history.length - 1; i >= 0; i--) _TimelineRow(event: a.history[i], first: i == a.history.length - 1, last: i == 0),
        ],
        if (isDemo && s != ApplicationStatus.draft) ...[
          const SizedBox(height: 20),
          _DemoReviewer(onDecide: (d) async {
            await context.read<AppDependencies>().facilityOwner.simulateReview(d);
            await onChanged();
          }),
        ],
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.event, required this.first, required this.last});
  final ApplicationEvent event;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(children: [
              Container(
                width: 14,
                height: 14,
                margin: const EdgeInsets.only(top: 3),
                decoration: BoxDecoration(
                  color: first ? event.status.color : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: event.status.color, width: 2.5),
                ),
              ),
              if (!last) Expanded(child: Container(width: 2, color: AppColors.border)),
            ]),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(event.status.label, style: TextStyle(fontWeight: FontWeight.w800, color: first ? event.status.color : AppColors.ink)),
                  Text(Fmt.dateTime(event.at), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  if (event.note != null && event.note!.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(event.note!, style: const TextStyle(fontSize: 13, height: 1.35)),
                  ],
                ]),
              ),
            ),
          ],
        ),
      );
}

/// Demo-only stand-in for the admin dashboard's verification officer.
class _DemoReviewer extends StatefulWidget {
  const _DemoReviewer({required this.onDecide});
  final Future<void> Function(ApplicationStatus) onDecide;

  @override
  State<_DemoReviewer> createState() => _DemoReviewerState();
}

class _DemoReviewerState extends State<_DemoReviewer> {
  ApplicationStatus? _busy;

  Future<void> _decide(ApplicationStatus d) async {
    setState(() => _busy = d);
    try {
      await widget.onDecide(d);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Widget _btn(ApplicationStatus d, String label) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: d.color, minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: 6)),
            onPressed: _busy == null ? () => _decide(d) : null,
            child: _busy == d
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _DashedBorder(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [
              Icon(Icons.science_rounded, color: AppColors.amber, size: 20),
              SizedBox(width: 6),
              Text('Demo: play the verification officer', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
            ]),
            const SizedBox(height: 4),
            const Text('In production this decision is made in the Super Admin dashboard.', style: TextStyle(fontSize: 12.5)),
            const SizedBox(height: 12),
            Row(children: [
              _btn(ApplicationStatus.approved, 'Approve'),
              _btn(ApplicationStatus.returned, 'Return for correction'),
              _btn(ApplicationStatus.rejected, 'Reject'),
            ]),
          ]),
        ),
      );
}

class _DashedBorder extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.amber
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(18)));
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 12) {
        canvas.drawPath(m.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
