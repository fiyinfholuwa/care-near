import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';

// ------------------------------------------------------------------ Patient chart

/// DR-S1: patient history and allergies are visible once the room opens.
class PatientChartPanel extends StatelessWidget {
  const PatientChartPanel({super.key, required this.chart, this.request});
  final PatientChart chart;
  final ConsultRequest? request;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _AllergyBlock(chart.allergies),
          const SizedBox(height: 12),
          AppCard(
            child: Row(
              children: [
                Avatar(name: chart.name, url: chart.photoUrl, size: 46),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(chart.name, style: Theme.of(context).textTheme.titleMedium),
                      Text('${chart.age} yrs · ${chart.sex}'),
                    ],
                  ),
                ),
                Pill('Blood ${chart.bloodGroup}', icon: Icons.bloodtype_rounded, color: AppColors.emergency),
              ],
            ),
          ),
          if (request != null) ...[
            const SizedBox(height: 12),
            _Section(title: 'Reason for consult', icon: Icons.assignment_rounded, items: [request!.triageSummary]),
          ],
          const SizedBox(height: 12),
          _Section(title: 'Conditions', icon: Icons.monitor_heart_rounded, items: chart.conditions, empty: 'No known conditions'),
          const SizedBox(height: 12),
          _Section(title: 'Current medications', icon: Icons.medication_rounded, items: chart.currentMedications, empty: 'None recorded'),
          const SizedBox(height: 12),
          _Section(title: 'Past consults', icon: Icons.history_rounded, items: chart.pastConsults, empty: 'First consult on CareNear'),
        ],
      );
}

class _AllergyBlock extends StatelessWidget {
  const _AllergyBlock(this.allergies);
  final List<Allergy> allergies;

  @override
  Widget build(BuildContext context) {
    if (allergies.isEmpty) {
      return const InfoBanner(icon: Icons.check_circle_rounded, color: AppColors.success, text: 'No known drug allergies (NKDA)');
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.emergencySoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.emergency, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.emergency),
              SizedBox(width: 8),
              Text('ALLERGIES', style: TextStyle(color: AppColors.emergency, fontWeight: FontWeight.w900, letterSpacing: .8)),
            ],
          ),
          const SizedBox(height: 8),
          for (final a in allergies)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: a.substance, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                  TextSpan(text: ' · ${a.reaction} · ${a.severity}', style: const TextStyle(color: AppColors.inkSoft)),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.icon, required this.items, this.empty = ''});
  final String title;
  final IconData icon;
  final List<String> items;
  final String empty;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
            ]),
            const SizedBox(height: 8),
            if (items.isEmpty)
              Text(empty, style: const TextStyle(color: AppColors.muted))
            else
              for (final i in items)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('•  $i', style: const TextStyle(height: 1.35)),
                ),
          ],
        ),
      );
}

// ------------------------------------------------------------------ SOAP notes

class SoapControllers {
  final subjective = TextEditingController();
  final objective = TextEditingController();
  final assessment = TextEditingController();
  final plan = TextEditingController();

  SoapNote get value => SoapNote(
        subjective: subjective.text,
        objective: objective.text,
        assessment: assessment.text,
        plan: plan.text,
      );

  void dispose() {
    for (final c in [subjective, objective, assessment, plan]) {
      c.dispose();
    }
  }
}

class SoapNotesPanel extends StatelessWidget {
  const SoapNotesPanel({super.key, required this.controllers});
  final SoapControllers controllers;

  @override
  Widget build(BuildContext context) {
    final fields = [
      ('S', 'Subjective', 'Symptoms and history in the patient\'s words', controllers.subjective),
      ('O', 'Objective', 'Observations, vitals shared, images reviewed', controllers.objective),
      ('A', 'Assessment', 'Working diagnosis', controllers.assessment),
      ('P', 'Plan', 'Treatment, advice, follow-up, referrals', controllers.plan),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const InfoBanner(text: 'Notes autosave as you type. Patients see a summary, never your full notes.'),
        const SizedBox(height: 12),
        for (final f in fields)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: f.$4,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: f.$2,
                hintText: f.$3,
                alignLabelWithHint: true,
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(12),
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: AppColors.mint,
                    child: Text(f.$1, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primaryDark)),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ------------------------------------------------------------------ Chat

class ConsultChatPanel extends StatefulWidget {
  const ConsultChatPanel({super.key, required this.patientName, this.opening});
  final String patientName;
  final String? opening;

  @override
  State<ConsultChatPanel> createState() => _ConsultChatPanelState();
}

class _ConsultChatPanelState extends State<ConsultChatPanel> with AutomaticKeepAliveClientMixin {
  final _input = TextEditingController();
  late final List<(bool, String, DateTime)> _messages = [
    if (widget.opening != null) (false, widget.opening!, DateTime.now()),
  ];

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send() {
    final t = _input.text.trim();
    if (t.isEmpty) return;
    setState(() => _messages.add((true, t, DateTime.now())));
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        Expanded(
          child: _messages.isEmpty
              ? const EmptyState(icon: Icons.chat_bubble_outline_rounded, title: 'No messages yet')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (_, i) {
                    final (mine, text, at) = _messages[i];
                    return Align(
                      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 280),
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: mine ? AppColors.primary : AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: mine ? null : Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(text, style: TextStyle(color: mine ? Colors.white : AppColors.ink)),
                            const SizedBox(height: 2),
                            Text(Fmt.time(at), style: TextStyle(fontSize: 10, color: mine ? Colors.white70 : AppColors.muted)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(hintText: 'Message ${widget.patientName.split(' ').first}…'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(onPressed: _send, icon: const Icon(Icons.send_rounded)),
            ],
          ),
        ),
      ],
    );
  }
}
