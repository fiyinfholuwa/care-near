import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/models.dart';
import '../onboarding_controller.dart';

/// Step 1: register a new facility (Method A) or claim an existing listing.
class StartStep extends StatefulWidget {
  const StartStep({super.key, required this.c});
  final OnboardingController c;

  @override
  State<StartStep> createState() => _StartStepState();
}

class _StartStepState extends State<StartStep> {
  Future<List<Facility>>? _results;
  Timer? _debounce;

  OnboardingController get c => widget.c;

  @override
  void initState() {
    super.initState();
    if (c.isClaim) _results = c.searchClaimable('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _search(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _results = c.searchClaimable(q));
    });
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const Text('Most pharmacies, hospitals and clinics in Lagos are already on our map. '
              'If yours is, claim it. Otherwise register it in about 10 minutes.'),
          const SizedBox(height: 16),
          _ChoiceCard(
            icon: Icons.add_business_rounded,
            title: 'Register a new facility',
            body: 'Add your details, pin your entrance on the map, upload your licences.',
            selected: c.kindChosen && !c.isClaim,
            onTap: c.chooseNew,
          ),
          const SizedBox(height: 12),
          _ChoiceCard(
            icon: Icons.storefront_rounded,
            title: 'Claim an existing listing',
            body: 'Your facility is already on CareNear. Prove you run it and manage it yourself.',
            selected: c.isClaim,
            onTap: () {
              c.chooseClaimMode();
              setState(() => _results = c.searchClaimable(''));
            },
          ),
          if (c.isClaim) ...[
            const SizedBox(height: 20),
            const SectionHeader('Find your listing'),
            TextField(
              onChanged: _search,
              decoration: const InputDecoration(hintText: 'Facility name or street', prefixIcon: Icon(Icons.search_rounded)),
            ),
            const SizedBox(height: 10),
            FutureBuilder<List<Facility>>(
              future: _results,
              builder: (context, snap) {
                if (!snap.hasData) return const SkeletonList(count: 3, height: 72);
                final list = snap.data!;
                if (list.isEmpty) {
                  return InfoBanner(
                    text: "Can't find it? Register it as a new facility instead.",
                    action: TextButton(onPressed: c.chooseNew, child: const Text('Register')),
                  );
                }
                return Column(
                  children: [
                    for (final f in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _ClaimRow(facility: f, selected: c.claimTarget?.id == f.id, onTap: () => c.claim(f)),
                      ),
                  ],
                );
              },
            ),
          ],
        ],
      );
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({required this.icon, required this.title, required this.body, required this.selected, required this.onTap});
  final IconData icon;
  final String title;
  final String body;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: selected ? AppColors.mint.withValues(alpha: .55) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: selected ? 2 : 1),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: selected ? AppColors.primary : AppColors.mint, borderRadius: BorderRadius.circular(14)),
                  child: Icon(icon, color: selected ? Colors.white : AppColors.primary, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink)),
                    const SizedBox(height: 4),
                    Text(body, style: const TextStyle(fontSize: 13, height: 1.35)),
                  ]),
                ),
                Icon(selected ? Icons.check_circle_rounded : Icons.radio_button_off_rounded, color: selected ? AppColors.primary : AppColors.muted),
              ],
            ),
          ),
        ),
      );
}

class _ClaimRow extends StatelessWidget {
  const _ClaimRow({required this.facility, required this.selected, required this.onTap});
  final Facility facility;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: selected ? AppColors.mint.withValues(alpha: .5) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: selected ? AppColors.primary : AppColors.border),
            ),
            child: Row(
              children: [
                AppImage(facility.photos.firstOrNull, width: 52, height: 52, radius: 12, fallbackIcon: facility.category.icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(facility.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                    Text('${facility.category.label} · ${facility.address}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5)),
                    const SizedBox(height: 4),
                    VerifiedBadge(facility.verification),
                  ]),
                ),
                Icon(selected ? Icons.check_circle_rounded : Icons.chevron_right_rounded, color: selected ? AppColors.primary : AppColors.muted),
              ],
            ),
          ),
        ),
      );
}
