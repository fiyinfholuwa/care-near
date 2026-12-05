import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../widgets/facility_editors.dart';
import '../onboarding_controller.dart';

/// Step 4: services, opening hours and payment methods.
class ServicesStep extends StatelessWidget {
  const ServicesStep({super.key, required this.c});
  final OnboardingController c;

  @override
  Widget build(BuildContext context) {
    final a = c.app;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const SectionHeader('Services you offer'),
        const Text('Patients search by need, e.g. "malaria test" or "X-ray". Pick everything you offer.', style: TextStyle(fontSize: 13)),
        const SizedBox(height: 10),
        ServicesEditor(category: a.category, selected: a.services, onChanged: (s) => c.update((x) => x.copyWith(services: s))),
        const SizedBox(height: 24),
        const SectionHeader('Opening hours'),
        HoursEditor(
          hours: a.hours,
          is24h: a.is24h,
          onChanged: (h, is24) => c.update((x) => x.copyWith(hours: h, is24h: is24)),
        ),
        const SizedBox(height: 8),
        const Text('"Open now" on the map is computed from these hours, so keep them accurate.', style: TextStyle(fontSize: 12.5)),
        const SizedBox(height: 24),
        const SectionHeader('Payment accepted'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in paymentOptions)
              FilterChip(
                label: Text(p),
                selected: a.paymentMethods.contains(p),
                selectedColor: AppColors.mint,
                onSelected: (v) => c.update((x) => x.copyWith(
                      paymentMethods: v ? [...x.paymentMethods, p] : x.paymentMethods.where((m) => m != p).toList(),
                    )),
              ),
          ],
        ),
      ],
    );
  }
}
