import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

/// State carried through triage → payment → waiting room.
class ConsultDraft {
  const ConsultDraft({required this.triage, required this.result, required this.channel, required this.fee, required this.draftId, this.paymentReference, this.forName});
  final TriageRequest triage;
  final TriageResult result;
  final ConsultChannel channel;
  final int fee;

  /// Stable id used as the payment idempotency key.
  final String draftId;
  final String? paymentReference;
  final String? forName;

  ConsultDraft paid(String reference) => ConsultDraft(
        triage: triage,
        result: result,
        channel: channel,
        fee: fee,
        draftId: draftId,
        paymentReference: reference,
        forName: forName,
      );
}

/// PRD §7.2 steps 1–2: describe the issue; red-flag rules interrupt with
/// emergency guidance BEFORE payment (PT-S1).
class TriageScreen extends StatefulWidget {
  const TriageScreen({super.key});

  @override
  State<TriageScreen> createState() => _TriageScreenState();
}

class _TriageScreenState extends State<TriageScreen> {
  final Set<String> _symptoms = {};
  final _desc = TextEditingController();
  String _duration = 'Today';
  double _severity = 4;
  ConsultChannel _channel = ConsultChannel.video;
  String? _forId;
  List<FamilyMember> _family = [];
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    context.read<AppDependencies>().profile.family().then((f) {
      if (mounted) setState(() => _family = f);
    });
  }

  @override
  void dispose() {
    _desc.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final deps = context.read<AppDependencies>();
    final request = TriageRequest(
      symptomIds: _symptoms.toList(),
      description: _desc.text.trim(),
      durationLabel: _duration,
      severity: _severity.round(),
      forMemberId: _forId,
    );
    setState(() => _checking = true);
    try {
      final result = await deps.consultations.triage(request);
      if (!mounted) return;
      if (result.isRedFlag) {
        await _showRedFlag(result);
        return;
      }
      context.push(
        Routes.payment,
        extra: ConsultDraft(
          triage: request,
          result: result,
          channel: _channel,
          fee: deps.consultations.instantConsultFee,
          draftId: 'cd_${DateTime.now().millisecondsSinceEpoch}',
          forName: _family.where((f) => f.id == _forId).firstOrNull?.name,
        ),
      );
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _showRedFlag(TriageResult r) async {
    final goEmergency = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.warning_rounded, color: AppColors.emergency, size: 48),
        title: const Text('This may be an emergency'),
        content: const Text(
          'Based on what you told us, please get in-person care now. An online consult is not safe for these symptoms.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppColors.emergency),
            onPressed: () => Navigator.pop(c, true),
            icon: const Icon(Icons.emergency_rounded),
            label: const Text('Show nearest emergency care'),
          ),
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Go back and edit')),
        ],
      ),
    );
    if (goEmergency == true && mounted) context.pushReplacement(Routes.emergency, extra: r.guidance);
  }

  @override
  Widget build(BuildContext context) {
    final symptoms = context.read<AppDependencies>().consultations.symptoms;
    final hasRedFlagSelected = symptoms.any((s) => s.isRedFlag && _symptoms.contains(s.id));
    final canContinue = _symptoms.isNotEmpty || _desc.text.trim().length > 3;

    return Scaffold(
      appBar: AppBar(title: const Text('Talk to a doctor')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const _Steps(current: 0),
          const SizedBox(height: 18),
          if (_family.isNotEmpty) ...[
            const SectionHeader('Who needs care?'),
            Wrap(spacing: 8, children: [
              ChoiceChip(label: const Text('Me'), selected: _forId == null, onSelected: (_) => setState(() => _forId = null)),
              for (final f in _family)
                ChoiceChip(label: Text('${f.name.split(' ').first} (${f.relation})'), selected: _forId == f.id, onSelected: (_) => setState(() => _forId = f.id)),
            ]),
            const SizedBox(height: 18),
          ],
          const SectionHeader('What is bothering you?'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in symptoms)
                FilterChip(
                  avatar: Icon(s.icon, size: 16, color: s.isRedFlag ? AppColors.emergency : AppColors.primary),
                  label: Text(s.label),
                  selected: _symptoms.contains(s.id),
                  selectedColor: s.isRedFlag ? AppColors.emergencySoft : AppColors.mint,
                  showCheckmark: false,
                  onSelected: (v) => setState(() => v ? _symptoms.add(s.id) : _symptoms.remove(s.id)),
                ),
            ],
          ),
          if (hasRedFlagSelected) ...[
            const SizedBox(height: 12),
            const InfoBanner(
              color: AppColors.emergency,
              icon: Icons.warning_amber_rounded,
              text: 'You picked a symptom that may need emergency care. We will check before you pay.',
            ),
          ],
          const SizedBox(height: 18),
          const SectionHeader('Describe it'),
          TextField(
            controller: _desc,
            maxLines: 4,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'e.g. "Fever and headache since yesterday, took paracetamol"',
              suffixIcon: IconButton(
                icon: const Icon(Icons.mic_none_rounded),
                onPressed: () => showSnack(context, 'Voice notes record here once the backend is connected.'),
              ),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => showSnack(context, 'Photo attached (demo)'),
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('Add a photo (rash, wound, lab result)'),
          ),
          const SizedBox(height: 18),
          const SectionHeader('How long?'),
          Wrap(spacing: 8, children: [
            for (final d in ['Today', '2–3 days', 'About a week', 'Longer'])
              ChoiceChip(label: Text(d), selected: _duration == d, onSelected: (_) => setState(() => _duration = d)),
          ]),
          const SizedBox(height: 18),
          Row(children: [
            const Text('How bad is it?', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink, fontSize: 16)),
            const Spacer(),
            Text('${_severity.round()}/10', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary)),
          ]),
          Slider(value: _severity, min: 1, max: 10, divisions: 9, onChanged: (v) => setState(() => _severity = v)),
          const SizedBox(height: 10),
          const SectionHeader('How do you want to talk?'),
          Row(children: [
            for (final c in ConsultChannel.values)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _ChannelTile(channel: c, selected: _channel == c, onTap: () => setState(() => _channel = c)),
                ),
              ),
          ]),
          const SizedBox(height: 8),
          const Text('Weak network? We switch video → audio → chat automatically.', style: TextStyle(fontSize: 12.5)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: LoadingButton(
            label: 'Continue · ${Fmt.money(context.read<AppDependencies>().consultations.instantConsultFee)}',
            loading: _checking,
            onPressed: canContinue ? _continue : null,
          ),
        ),
      ),
    );
  }
}

class _ChannelTile extends StatelessWidget {
  const _ChannelTile({required this.channel, required this.selected, required this.onTap});
  final ConsultChannel channel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: selected ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: selected ? AppColors.primary : AppColors.border)),
            child: Column(children: [
              Icon(channel.icon, color: selected ? Colors.white : AppColors.primary),
              const SizedBox(height: 6),
              Text(channel.label.split(' ').first,
                  style: TextStyle(fontWeight: FontWeight.w700, color: selected ? Colors.white : AppColors.ink)),
            ]),
          ),
        ),
      );
}

/// Shared 3-step progress indicator for the consult flow.
class _Steps extends StatelessWidget {
  const _Steps({required this.current});
  final int current;

  @override
  Widget build(BuildContext context) => ConsultSteps(current: current);
}

class ConsultSteps extends StatelessWidget {
  const ConsultSteps({super.key, required this.current});
  final int current;

  @override
  Widget build(BuildContext context) {
    const labels = ['Symptoms', 'Payment', 'Doctor'];
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 5,
                  decoration: BoxDecoration(
                    color: i <= current ? AppColors.primary : AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 6),
                Text(labels[i],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: i == current ? FontWeight.w800 : FontWeight.w500,
                      color: i <= current ? AppColors.primaryDark : AppColors.muted,
                    )),
              ],
            ),
          ),
          if (i < labels.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }
}
