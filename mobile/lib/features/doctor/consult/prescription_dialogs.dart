import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/models.dart';

/// Blocking allergy warning. Returns the clinical reason when the doctor
/// explicitly acknowledges, or null when cancelled.
Future<String?> showAllergyBlockDialog(BuildContext context, {required Drug drug, required SafetyWarning warning}) =>
    showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _AllergyDialog(drug: drug, warning: warning),
    );

class _AllergyDialog extends StatefulWidget {
  const _AllergyDialog({required this.drug, required this.warning});
  final Drug drug;
  final SafetyWarning warning;

  @override
  State<_AllergyDialog> createState() => _AllergyDialogState();
}

class _AllergyDialogState extends State<_AllergyDialog> {
  bool _ack = false;
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  bool get _valid => _ack && _reason.text.trim().length >= 5;

  @override
  Widget build(BuildContext context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.emergency, width: 2),
        ),
        icon: const CircleAvatar(
          radius: 26,
          backgroundColor: AppColors.emergencySoft,
          child: Icon(Icons.dangerous_rounded, color: AppColors.emergency, size: 30),
        ),
        title: const Text('Allergy conflict', style: TextStyle(color: AppColors.emergency, fontWeight: FontWeight.w800)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.warning.message, style: const TextStyle(color: AppColors.ink, height: 1.4)),
              const SizedBox(height: 12),
              CheckboxListTile(
                value: _ack,
                onChanged: (v) => setState(() => _ack = v ?? false),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.emergency,
                title: const Text(
                  'I acknowledge the recorded allergy and take clinical responsibility for prescribing this drug.',
                  style: TextStyle(fontSize: 13),
                ),
              ),
              TextField(
                controller: _reason,
                onChanged: (_) => setState(() {}),
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Clinical reason (required)'),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Choose another drug'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.emergency),
            onPressed: _valid ? () => Navigator.pop(context, _reason.text.trim()) : null,
            child: const Text('Add anyway'),
          ),
        ],
      );
}

/// Non-blocking interaction warning.
Future<bool> showInteractionDialog(BuildContext context, {required Drug drug, required SafetyWarning warning}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const CircleAvatar(
          radius: 26,
          backgroundColor: AppColors.amberSoft,
          child: Icon(Icons.warning_amber_rounded, color: AppColors.amber, size: 30),
        ),
        title: const Text('Possible interaction'),
        content: Text(warning.message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.amber),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Add'),
          ),
        ],
      ),
    ) ??
    false;

/// Dose / frequency / duration editor. Prefills the drug's defaults.
Future<PrescriptionItem?> showItemEditor(BuildContext context, {Drug? drug, PrescriptionItem? existing}) =>
    showModalBottomSheet<PrescriptionItem>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ItemEditor(drug: drug, existing: existing),
    );

class _ItemEditor extends StatefulWidget {
  const _ItemEditor({this.drug, this.existing});
  final Drug? drug;
  final PrescriptionItem? existing;

  @override
  State<_ItemEditor> createState() => _ItemEditorState();
}

class _ItemEditorState extends State<_ItemEditor> {
  late final String _name = widget.existing?.drug ?? '${widget.drug!.name} ${widget.drug!.strength}';
  late final _dose = TextEditingController(text: widget.existing?.dose ?? widget.drug?.defaultDose ?? '');
  late final _freq = TextEditingController(text: widget.existing?.frequency ?? widget.drug?.defaultFrequency ?? '');
  late final _notes = TextEditingController(text: widget.existing?.instructions ?? '');
  late int _days = widget.existing?.durationDays ?? 5;

  @override
  void dispose() {
    _dose.dispose();
    _freq.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    if (_dose.text.trim().isEmpty || _freq.text.trim().isEmpty) return;
    Navigator.pop(
      context,
      PrescriptionItem(
        drug: _name,
        dose: _dose.text.trim(),
        frequency: _freq.text.trim(),
        durationDays: _days,
        instructions: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_name, style: Theme.of(context).textTheme.titleLarge),
            if (widget.drug != null) Text(widget.drug!.drugClass),
            const SizedBox(height: 16),
            TextField(controller: _dose, decoration: const InputDecoration(labelText: 'Dose')),
            const SizedBox(height: 12),
            TextField(controller: _freq, decoration: const InputDecoration(labelText: 'Frequency')),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Duration', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink)),
                const Spacer(),
                IconButton.outlined(onPressed: _days > 1 ? () => setState(() => _days--) : null, icon: const Icon(Icons.remove)),
                SizedBox(
                  width: 72,
                  child: Text('$_days days', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                ),
                IconButton.outlined(onPressed: _days < 90 ? () => setState(() => _days++) : null, icon: const Icon(Icons.add)),
              ],
            ),
            const SizedBox(height: 12),
            TextField(controller: _notes, decoration: const InputDecoration(labelText: 'Instructions (optional)', hintText: 'e.g. Take after food')),
            const SizedBox(height: 20),
            FilledButton(onPressed: _save, child: Text(widget.existing == null ? 'Add to prescription' : 'Save changes')),
          ],
        ),
      );
}

/// Digital-signature confirmation.
Future<bool> showSignatureSheet(
  BuildContext context, {
  required String doctorName,
  required String licence,
  required String patientName,
  required int itemCount,
}) async {
  final now = DateTime.now();
  return await showModalBottomSheet<bool>(
        context: context,
        showDragHandle: true,
        builder: (c) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sign prescription', style: Theme.of(c).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text('$itemCount item${itemCount == 1 ? '' : 's'} for $patientName'),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.mint.withValues(alpha: .5),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primary.withValues(alpha: .3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(doctorName,
                        style: const TextStyle(fontSize: 22, fontStyle: FontStyle.italic, fontWeight: FontWeight.w600, color: AppColors.primaryDark)),
                    const Divider(height: 20),
                    _kv('Licence', licence),
                    _kv('Time-stamp', Fmt.dateTime(now)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => Navigator.pop(c, true),
                icon: const Icon(Icons.verified_rounded),
                label: const Text('Sign & send to patient'),
              ),
            ],
          ),
        ),
      ) ??
      false;
}

Widget _kv(String k, String v) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          SizedBox(width: 90, child: Text(k, style: const TextStyle(color: AppColors.inkSoft, fontSize: 13))),
          Expanded(child: Text(v, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600, fontSize: 13))),
        ],
      ),
    );

/// Success confirmation with QR for pharmacist verification.
Future<void> showPrescriptionIssued(BuildContext context, Prescription rx) => showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        icon: const CircleAvatar(
          radius: 26,
          backgroundColor: AppColors.successSoft,
          child: Icon(Icons.check_rounded, color: AppColors.success, size: 32),
        ),
        title: const Text('Delivered to patient'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QrImageView(data: rx.qrPayload, size: 170, eyeStyle: const QrEyeStyle(color: AppColors.ink, eyeShape: QrEyeShape.square)),
            const SizedBox(height: 8),
            SelectableText(rx.code, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: 1.2, color: AppColors.ink)),
            const SizedBox(height: 4),
            Text('Signed ${Fmt.dateTime(rx.issuedAt)}', style: const TextStyle(fontSize: 12.5)),
            const SizedBox(height: 10),
            const Text(
              'The patient can now see the 5 nearest open pharmacies. Pharmacists scan the QR to verify the prescription and your licence.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5),
            ),
          ],
        ),
        actions: [FilledButton(onPressed: () => Navigator.pop(c), child: const Text('Done'))],
      ),
    );
