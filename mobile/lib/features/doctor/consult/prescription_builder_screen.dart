import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/session_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import 'prescription_dialogs.dart';

/// DR-S2: e-prescription with drug search, allergy / interaction checks and a
/// digital signature.
class PrescriptionBuilderScreen extends StatefulWidget {
  const PrescriptionBuilderScreen({super.key, required this.consultationId});
  final String consultationId;

  @override
  State<PrescriptionBuilderScreen> createState() => _PrescriptionBuilderScreenState();
}

class _PrescriptionBuilderScreenState extends State<PrescriptionBuilderScreen> {
  final _diagnosis = TextEditingController();
  final _search = TextEditingController();
  Timer? _debounce;

  PatientChart? _chart;
  List<Drug> _results = const [];
  bool _searching = false;
  final List<PrescriptionItem> _items = [];
  final List<String> _acknowledged = [];

  AppDependencies get _deps => context.read<AppDependencies>();

  @override
  void initState() {
    super.initState();
    _deps.practice.chartForConsultation(widget.consultationId).then((c) {
      if (mounted) setState(() => _chart = c);
    });
    _runSearch('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _diagnosis.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () => _runSearch(q));
  }

  Future<void> _runSearch(String q) async {
    setState(() => _searching = true);
    try {
      final r = await _deps.practice.searchDrugs(q);
      if (mounted) setState(() => _results = r);
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _pick(Drug drug) async {
    final chart = _chart;
    if (chart == null) {
      showSnack(context, 'Loading patient chart…');
      return;
    }
    FocusScope.of(context).unfocus();
    final warnings = _deps.practice.checkDrug(drug, chart);

    for (final w in warnings) {
      if (!mounted) return;
      if (w.blocking) {
        final reason = await showAllergyBlockDialog(context, drug: drug, warning: w);
        if (reason == null) return;
        _acknowledged.add('${w.message} | Reason: $reason');
      } else {
        final ok = await showInteractionDialog(context, drug: drug, warning: w);
        if (!ok) return;
        _acknowledged.add(w.message);
      }
    }
    if (!mounted) return;
    final item = await showItemEditor(context, drug: drug);
    if (item != null && mounted) setState(() => _items.add(item));
  }

  Future<void> _edit(int index) async {
    final current = _items[index];
    final item = await showItemEditor(context, existing: current);
    if (item != null && mounted) setState(() => _items[index] = item);
  }

  Future<void> _sign() async {
    final user = context.read<SessionController>().user;
    final doctor = (await _deps.practice.profile()).doctor;
    if (!mounted) return;
    final confirmed = await showSignatureSheet(
      context,
      doctorName: user?.name ?? doctor.name,
      licence: doctor.licenceNumber,
      patientName: _chart?.name ?? 'Patient',
      itemCount: _items.length,
    );
    if (!confirmed || !mounted) return;

    try {
      final rx = await _deps.practice.issuePrescription(
        consultationId: widget.consultationId,
        items: _items,
        note: const SoapNote(),
        diagnosis: _diagnosis.text.trim().isEmpty ? null : _diagnosis.text.trim(),
        acknowledgedWarnings: _acknowledged,
      );
      if (!mounted) return;
      await showPrescriptionIssued(context, rx);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final chart = _chart;
    return Scaffold(
      appBar: AppBar(title: const Text('New prescription')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (chart != null) _PatientStrip(chart),
          const SizedBox(height: 14),
          TextField(
            controller: _diagnosis,
            decoration: const InputDecoration(labelText: 'Diagnosis', prefixIcon: Icon(Icons.assignment_rounded)),
          ),
          const SizedBox(height: 20),
          SectionHeader('Items (${_items.length})'),
          if (_items.isEmpty)
            const AppCard(child: Text('Search below and tap a drug to add it.'))
          else
            for (var i = 0; i < _items.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ItemTile(
                  item: _items[i],
                  onEdit: () => _edit(i),
                  onRemove: () => setState(() => _items.removeAt(i)),
                ),
              ),
          const SizedBox(height: 16),
          const SectionHeader('Add a drug'),
          TextField(
            controller: _search,
            onChanged: _onSearch,
            decoration: InputDecoration(
              hintText: 'Search drug name or class',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searching
                  ? const Padding(padding: EdgeInsets.all(14), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)))
                  : null,
            ),
          ),
          const SizedBox(height: 8),
          for (final d in _results)
            _DrugTile(
              drug: d,
              flagged: chart != null && _deps.practice.checkDrug(d, chart).any((w) => w.blocking),
              onTap: () => _pick(d),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton.icon(
          onPressed: _items.isEmpty ? null : _sign,
          icon: const Icon(Icons.draw_rounded),
          label: const Text('Sign & send'),
        ),
      ),
    );
  }
}

class _PatientStrip extends StatelessWidget {
  const _PatientStrip(this.chart);
  final PatientChart chart;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Avatar(name: chart.name, url: chart.photoUrl, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(chart.name, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
                  Text(
                    chart.allergies.isEmpty
                        ? 'No known drug allergies'
                        : 'Allergies: ${chart.allergies.map((a) => a.substance).join(', ')}',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: chart.allergies.isEmpty ? AppColors.success : AppColors.emergency,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item, required this.onEdit, required this.onRemove});
  final PrescriptionItem item;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => AppCard(
        onTap: onEdit,
        padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
        child: Row(
          children: [
            const CircleAvatar(backgroundColor: AppColors.mint, child: Icon(Icons.medication_rounded, color: AppColors.primary)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.drug, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
                  Text('${item.dose} · ${item.frequency} · ${item.durationDays} days', style: const TextStyle(fontSize: 12.5)),
                  if (item.instructions != null && item.instructions!.isNotEmpty)
                    Text(item.instructions!, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
            IconButton(onPressed: onRemove, icon: const Icon(Icons.delete_outline_rounded, color: AppColors.emergency)),
          ],
        ),
      );
}

class _DrugTile extends StatelessWidget {
  const _DrugTile({required this.drug, required this.flagged, required this.onTap});
  final Drug drug;
  final bool flagged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        onTap: onTap,
        leading: Icon(Icons.medication_liquid_rounded, color: flagged ? AppColors.emergency : AppColors.primary),
        title: Text('${drug.name} ${drug.strength}', style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink)),
        subtitle: Text(drug.drugClass),
        trailing: flagged
            ? const Pill('Allergy', icon: Icons.warning_rounded, color: AppColors.emergency, dense: true)
            : const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
      );
}
