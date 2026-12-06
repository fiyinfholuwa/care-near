import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

/// PRD §8.1 Health records: allergies, conditions, medications, vitals, documents.
class RecordsScreen extends StatelessWidget {
  const RecordsScreen({super.key});

  void _upload(BuildContext context) => showModalBottomSheet(
        context: context,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final t in [
                (Icons.biotech_rounded, 'Lab result'),
                (Icons.image_rounded, 'Imaging (X-ray, scan)'),
                (Icons.description_rounded, 'Other document'),
              ])
                ListTile(
                  leading: Icon(t.$1, color: AppColors.primary),
                  title: Text(t.$2, style: const TextStyle(fontWeight: FontWeight.w600)),
                  onTap: () {
                    Navigator.pop(ctx);
                    showSnack(context, '${t.$2} uploaded and encrypted.');
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Health records')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _upload(context),
          icon: const Icon(Icons.upload_file_rounded),
          label: const Text('Upload'),
        ),
        body: AsyncView<HealthProfile>(
          load: () => context.read<AppDependencies>().profile.healthProfile(),
          builder: (context, h, _) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            children: [
              Row(children: [
                Expanded(child: _StatTile(label: 'Blood group', value: h.bloodGroup, icon: Icons.bloodtype_rounded, color: AppColors.emergency)),
                const SizedBox(width: 12),
                Expanded(child: _StatTile(label: 'Genotype', value: h.genotype, icon: Icons.science_rounded, color: AppColors.info)),
              ]),
              const SizedBox(height: 22),
              const SectionHeader('Allergies'),
              if (h.allergies.isEmpty) const Text('No known allergies'),
              for (final a in h.allergies) Padding(padding: const EdgeInsets.only(bottom: 10), child: _AllergyCard(allergy: a)),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _ListBlock(title: 'Conditions', icon: Icons.healing_rounded, items: h.conditions)),
                  const SizedBox(width: 12),
                  Expanded(child: _ListBlock(title: 'Medications', icon: Icons.medication_rounded, items: h.medications)),
                ],
              ),
              const SizedBox(height: 22),
              const SectionHeader('Vitals'),
              GridView.count(
                padding: EdgeInsets.zero,
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.45,
                children: [for (final v in h.vitals) _VitalTile(vital: v)],
              ),
              const SizedBox(height: 22),
              const SectionHeader('Documents'),
              for (var i = 0; i < h.documents.length; i++) _DocTile(doc: h.documents[i], last: i == h.documents.length - 1),
            ],
          ),
        ),
      );
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value, required this.icon, required this.color});
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Row(
          children: [
            CircleAvatar(backgroundColor: color.withValues(alpha: .1), child: Icon(icon, color: color)),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12)),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.ink)),
              ],
            ),
          ],
        ),
      );
}

class _AllergyCard extends StatelessWidget {
  const _AllergyCard({required this.allergy});
  final Allergy allergy;

  @override
  Widget build(BuildContext context) {
    final severe = allergy.severity == 'severe';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.emergencySoft.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: severe ? AppColors.emergency : AppColors.coral, width: 4)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: severe ? AppColors.emergency : AppColors.coral),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(allergy.substance, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                Text(allergy.reaction, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
          Pill(allergy.severity[0].toUpperCase() + allergy.severity.substring(1),
              color: severe ? AppColors.emergency : AppColors.coral, dense: true),
        ],
      ),
    );
  }
}

class _ListBlock extends StatelessWidget {
  const _ListBlock({required this.title, required this.icon, required this.items});
  final String title;
  final IconData icon;
  final List<String> items;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
            ]),
            const SizedBox(height: 8),
            if (items.isEmpty) const Text('None recorded', style: TextStyle(fontSize: 13)),
            for (final i in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('• $i', style: const TextStyle(fontSize: 13, color: AppColors.ink)),
              ),
          ],
        ),
      );
}

class _VitalTile extends StatelessWidget {
  const _VitalTile({required this.vital});
  final Vital vital;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(children: [
              Icon(vital.icon, size: 18, color: AppColors.coral),
              const SizedBox(width: 6),
              Expanded(child: Text(vital.label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5))),
            ]),
            Text.rich(TextSpan(children: [
              TextSpan(text: vital.value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.ink)),
              TextSpan(text: ' ${vital.unit}', style: const TextStyle(fontSize: 12, color: AppColors.inkSoft)),
            ])),
            Text(Fmt.relative(vital.recordedAt), style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
          ],
        ),
      );
}

class _DocTile extends StatelessWidget {
  const _DocTile({required this.doc, required this.last});
  final MedicalDocument doc;
  final bool last;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 24,
              child: Column(children: [
                Container(
                  margin: const EdgeInsets.only(top: 18),
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle, border: Border.all(color: AppColors.mint, width: 3)),
                ),
                if (!last) Expanded(child: Container(width: 2, color: AppColors.border)),
              ]),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  padding: const EdgeInsets.all(12),
                  onTap: () => showSnack(context, 'Opening ${doc.title}'),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(doc.title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                            Text([doc.type, ?doc.source].join(' · '), style: const TextStyle(fontSize: 12.5)),
                          ],
                        ),
                      ),
                      Text(Fmt.date(doc.date), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}
