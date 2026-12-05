import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/models.dart';
import '../onboarding_controller.dart';

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Step 6: summary of everything, with Edit links, and the consent box.
class ReviewStep extends StatelessWidget {
  const ReviewStep({super.key, required this.c});
  final OnboardingController c;

  @override
  Widget build(BuildContext context) {
    final a = c.app;
    final hours = a.is24h
        ? 'Open 24 hours, every day'
        : a.hours.map((h) => '${_days[h.weekday - 1]} ${Fmt.clock(h.openMinute)}–${Fmt.clock(h.closeMinute)}').join('\n');
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (a.reviewerNote != null && a.reviewerNote!.isNotEmpty && a.status == ApplicationStatus.returned)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: InfoBanner(icon: Icons.assignment_return_rounded, color: AppColors.coral, text: 'Reviewer note: ${a.reviewerNote}'),
          ),
        _Section(
          title: c.isClaim ? 'Claiming an existing listing' : 'New facility',
          step: OnboardingStep.start,
          c: c,
          lines: [c.isClaim ? 'You will manage the listing once ownership is confirmed.' : 'A new listing will be created after verification.'],
        ),
        _Section(
          title: 'Basics',
          step: OnboardingStep.basics,
          c: c,
          lines: [
            a.name,
            a.category.label + (a.isEmergencyCapable ? ' · 24h emergency unit' : ''),
            a.phone,
            if (a.email != null && a.email!.isNotEmpty) a.email!,
            if (a.licenceNumber != null && a.licenceNumber!.isNotEmpty) 'Licence ${a.licenceNumber}',
          ],
        ),
        _Section(
          title: 'Location',
          step: OnboardingStep.location,
          c: c,
          lines: [
            a.address,
            if (a.landmark != null && a.landmark!.isNotEmpty) a.landmark!,
            'Pin ${a.location.lat.toStringAsFixed(5)}, ${a.location.lng.toStringAsFixed(5)}',
          ],
        ),
        _Section(
          title: 'Services & hours',
          step: OnboardingStep.services,
          c: c,
          lines: [a.services.join(' · '), hours, if (a.paymentMethods.isNotEmpty) 'Accepts ${a.paymentMethods.join(', ')}'],
        ),
        _Section(
          title: 'Documents',
          step: OnboardingStep.documents,
          c: c,
          lines: [for (final d in a.documents) '✓ ${d.type.label}'],
          warning: a.missingDocuments.isEmpty ? null : 'Missing: ${a.missingDocuments.map((d) => d.label).join(', ')}',
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: c.consent ? AppColors.mint.withValues(alpha: .5) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.consent ? AppColors.primary : AppColors.border),
          ),
          child: CheckboxListTile(
            value: c.consent,
            onChanged: (v) => c.setConsent(v ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text(
              'I confirm I am authorised to represent this facility and the information is accurate.',
              style: TextStyle(fontSize: 13.5, color: AppColors.ink, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'False information can lead to suspension. Paying for a plan never buys the verified badge.',
          style: TextStyle(fontSize: 12.5),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.step, required this.c, required this.lines, this.warning});
  final String title;
  final OnboardingStep step;
  final OnboardingController c;
  final List<String> lines;
  final String? warning;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: AppCard(
          padding: const EdgeInsets.fromLTRB(14, 6, 6, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 15))),
                TextButton(onPressed: () => c.goTo(step), child: const Text('Edit')),
              ]),
              for (final l in lines.where((l) => l.trim().isNotEmpty))
                Padding(
                  padding: const EdgeInsets.only(bottom: 3, right: 8),
                  child: Text(l, style: const TextStyle(height: 1.35)),
                ),
              if (warning != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: 8),
                  child: Text(warning!, style: const TextStyle(color: AppColors.emergency, fontWeight: FontWeight.w700, fontSize: 12.5)),
                ),
            ],
          ),
        ),
      );
}
