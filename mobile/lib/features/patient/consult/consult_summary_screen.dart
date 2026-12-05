import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../app/session_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import '../nearby/widgets/facility_card.dart';

/// PRD §7.2 steps 6–7: summary, prescription, "Get it near you", rating,
/// follow-up window.
class ConsultSummaryScreen extends StatefulWidget {
  const ConsultSummaryScreen({super.key, required this.consultationId});
  final String consultationId;

  @override
  State<ConsultSummaryScreen> createState() => _ConsultSummaryScreenState();
}

class _ConsultSummaryScreenState extends State<ConsultSummaryScreen> {
  late final Future<(Consultation, Prescription?, List<NearbyFacility>)> _data = _load();
  int _stars = 0;
  final _comment = TextEditingController();
  bool _rated = false;

  Future<(Consultation, Prescription?, List<NearbyFacility>)> _load() async {
    final deps = context.read<AppDependencies>();
    final origin = context.read<SessionController>().location.point;
    final c = await deps.consultations.getById(widget.consultationId);
    final rx = c.prescriptionId == null ? null : await deps.prescriptions.getById(c.prescriptionId!);
    final pharmacies = rx == null ? <NearbyFacility>[] : await deps.facilities.nearestOpenPharmacies(origin, limit: 3);
    if (c.rating != null) _rated = true;
    return (c, rx, pharmacies);
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _rate() async {
    await context.read<AppDependencies>().consultations.rate(widget.consultationId, _stars, _comment.text.trim());
    if (!mounted) return;
    setState(() => _rated = true);
    showSnack(context, 'Thanks for your feedback');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Consultation summary'),
          leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => context.go(Routes.home)),
        ),
        body: FutureBuilder(
          future: _data,
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final (c, rx, pharmacies) = snap.data!;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(gradient: AppColors.heroGradient, borderRadius: BorderRadius.circular(22)),
                  child: Row(children: [
                    Avatar(name: c.doctor.name, url: c.doctor.photoUrl, size: 54),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Consult complete', style: TextStyle(color: Colors.white70, fontSize: 13)),
                        Text(c.doctor.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                        Text('${c.channel.label} · ${Fmt.dateTime(c.startedAt)}', style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(height: 18),
                const SectionHeader("Doctor's summary"),
                AppCard(child: Text(c.summary ?? 'Your doctor is writing your notes.', style: const TextStyle(height: 1.5, color: AppColors.ink))),
                if (rx != null) ...[
                  const SizedBox(height: 18),
                  const SectionHeader('Prescription'),
                  AppCard(
                    onTap: () => context.push(Routes.prescription(rx.id)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        const Icon(Icons.receipt_long_rounded, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(rx.code, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                        const Spacer(),
                        const Pill('Signed', icon: Icons.verified_rounded, dense: true),
                      ]),
                      const SizedBox(height: 10),
                      for (final i in rx.items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text('• ${i.drug} — ${i.dose}, ${i.frequency.toLowerCase()}, ${i.durationDays} days',
                              style: const TextStyle(color: AppColors.ink)),
                        ),
                      const SizedBox(height: 6),
                      const Text('View QR code for the pharmacist →', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                  const SizedBox(height: 18),
                  SectionHeader('Get it near you', action: 'See 5', onAction: () => context.push(Routes.prescription(rx.id))),
                  for (final p in pharmacies) Padding(padding: const EdgeInsets.only(bottom: 10), child: FacilityCard(item: p)),
                ],
                const SizedBox(height: 10),
                InfoBanner(
                  icon: Icons.forum_rounded,
                  color: AppColors.primary,
                  text: c.followUpUntil == null
                      ? 'Free follow-up chat is open for 72 hours.'
                      : 'Free follow-up chat open until ${Fmt.dateTime(c.followUpUntil!)}.',
                  action: TextButton(onPressed: () => context.push(Routes.room(c.id)), child: const Text('Chat')),
                ),
                const SizedBox(height: 22),
                const SectionHeader('How was your consult?'),
                AppCard(
                  child: _rated
                      ? const Row(children: [
                          Icon(Icons.check_circle_rounded, color: AppColors.success),
                          SizedBox(width: 8),
                          Text('Thanks! Your rating helps other patients.', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink)),
                        ])
                      : Column(children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var i = 1; i <= 5; i++)
                                IconButton(
                                  iconSize: 38,
                                  onPressed: () => setState(() => _stars = i),
                                  icon: Icon(i <= _stars ? Icons.star_rounded : Icons.star_outline_rounded,
                                      color: i <= _stars ? AppColors.amber : AppColors.muted),
                                ),
                            ],
                          ),
                          if (_stars > 0) ...[
                            TextField(controller: _comment, maxLines: 2, decoration: const InputDecoration(hintText: 'Anything to add? (optional)')),
                            const SizedBox(height: 10),
                            FilledButton(onPressed: _rate, child: const Text('Submit rating')),
                          ],
                        ]),
                ),
              ],
            );
          },
        ),
      );
}
