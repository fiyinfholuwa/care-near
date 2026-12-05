import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

class PrescriptionsScreen extends StatelessWidget {
  const PrescriptionsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Prescriptions')),
        body: AsyncView<List<Prescription>>(
          load: () => context.read<AppDependencies>().prescriptions.list(),
          loading: const SkeletonList(count: 3, height: 110),
          builder: (context, list, reload) {
            if (list.isEmpty) {
              return const EmptyState(
                icon: Icons.receipt_long_rounded,
                title: 'No prescriptions yet',
                message: 'When a doctor prescribes medicine it appears here with the nearest open pharmacies.',
              );
            }
            final active = list.where((p) => p.isActive).toList();
            final past = list.where((p) => !p.isActive).toList();
            return RefreshIndicator(
              onRefresh: () async => reload(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (active.isNotEmpty) ...[
                    const SectionHeader('Active'),
                    for (final p in active) Padding(padding: const EdgeInsets.only(bottom: 12), child: _RxCard(rx: p, active: true)),
                    const SizedBox(height: 8),
                  ],
                  if (past.isNotEmpty) ...[
                    const SectionHeader('Past'),
                    for (final p in past) Padding(padding: const EdgeInsets.only(bottom: 12), child: _RxCard(rx: p, active: false)),
                  ],
                ],
              ),
            );
          },
        ),
      );
}

class _RxCard extends StatelessWidget {
  const _RxCard({required this.rx, required this.active});
  final Prescription rx;
  final bool active;

  @override
  Widget build(BuildContext context) => AppCard(
        onTap: () => context.push(Routes.prescription(rx.id)),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: active ? AppColors.mint : AppColors.border.withValues(alpha: .6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.medication_rounded, color: active ? AppColors.primary : AppColors.muted),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(rx.diagnosis ?? 'Prescription',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 15)),
                    ),
                    if (active) const Pill('Active', color: AppColors.success, dense: true),
                  ]),
                  const SizedBox(height: 2),
                  Text('${rx.doctorName} · ${Fmt.date(rx.issuedAt)}', style: const TextStyle(fontSize: 12.5)),
                  const SizedBox(height: 6),
                  Row(children: [
                    Text(rx.code, style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.primaryDark)),
                    const Text('  ·  ', style: TextStyle(color: AppColors.muted)),
                    Text('${rx.items.length} item${rx.items.length == 1 ? '' : 's'}', style: const TextStyle(fontSize: 12)),
                  ]),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      );
}
