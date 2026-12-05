import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

class DoctorPatientsScreen extends StatefulWidget {
  const DoctorPatientsScreen({super.key});

  @override
  State<DoctorPatientsScreen> createState() => _DoctorPatientsScreenState();
}

class _DoctorPatientsScreenState extends State<DoctorPatientsScreen> {
  String _query = '';
  bool _followUpsOnly = false;

  @override
  Widget build(BuildContext context) {
    final practice = context.read<AppDependencies>().practice;
    return Scaffold(
      appBar: AppBar(title: const Text('Patients')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: const InputDecoration(hintText: 'Search patients', prefixIcon: Icon(Icons.search_rounded)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Follow-up due'),
                  selected: _followUpsOnly,
                  onSelected: (v) => setState(() => _followUpsOnly = v),
                ),
              ],
            ),
          ),
          Expanded(
            child: AsyncView<List<PatientSummary>>(
              load: practice.patients,
              loading: const SkeletonList(count: 5, height: 76),
              builder: (_, all, _) {
                final items = all.where((p) {
                  if (_followUpsOnly && p.followUpDue == null) return false;
                  return _query.isEmpty || p.name.toLowerCase().contains(_query) || p.lastReason.toLowerCase().contains(_query);
                }).toList();
                if (items.isEmpty) {
                  return const EmptyState(icon: Icons.person_search_rounded, title: 'No patients match');
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _PatientTile(items[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PatientTile extends StatelessWidget {
  const _PatientTile(this.p);
  final PatientSummary p;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => showModalBottomSheet<void>(context: context, showDragHandle: true, builder: (_) => _PatientSheet(p)),
        child: Row(
          children: [
            Avatar(name: p.name, url: p.photoUrl, size: 46),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
                  Text('${p.age} · ${p.sex} · ${p.lastReason}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5)),
                  Text('Last seen ${Fmt.relative(p.lastConsult)}', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
            if (p.followUpDue != null) const Pill('Follow-up due', color: AppColors.amber, dense: true),
          ],
        ),
      );
}

class _PatientSheet extends StatelessWidget {
  const _PatientSheet(this.p);
  final PatientSummary p;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Avatar(name: p.name, url: p.photoUrl, size: 60),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name, style: Theme.of(context).textTheme.titleLarge),
                      Text('${p.age} years · ${p.sex == 'F' ? 'Female' : 'Male'}'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _Row(Icons.history_rounded, 'Last consult', '${Fmt.date(p.lastConsult)} · ${p.lastReason}'),
            if (p.followUpDue != null) _Row(Icons.event_repeat_rounded, 'Follow-up due', Fmt.date(p.followUpDue!)),
            const _Row(Icons.lock_rounded, 'Record access', 'Granted by patient consent for this care episode'),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      showSnack(context, 'Follow-up message sent to ${p.name.split(' ').first}');
                    },
                    icon: const Icon(Icons.chat_rounded),
                    label: const Text('Message'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      showSnack(context, 'Follow-up scheduled');
                    },
                    icon: const Icon(Icons.event_rounded),
                    label: const Text('Follow-up'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}

class _Row extends StatelessWidget {
  const _Row(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  Text(value, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      );
}
