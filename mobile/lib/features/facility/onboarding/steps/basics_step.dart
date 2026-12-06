import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/models.dart';
import '../onboarding_controller.dart';

/// Step 2: name, category, contact and licence number.
class BasicsStep extends StatelessWidget {
  const BasicsStep({super.key, required this.c});
  final OnboardingController c;

  static const _emergencyCats = {FacilityCategory.hospital, FacilityCategory.clinic, FacilityCategory.emergency};

  String _licenceLabel(FacilityCategory cat) => switch (cat) {
        FacilityCategory.pharmacy => 'PCN premises number',
        FacilityCategory.lab => 'MLSCN accreditation number',
        FacilityCategory.gym || FacilityCategory.spa => 'CAC registration number',
        _ => 'HEFAMAA / State MoH licence',
      };

  @override
  Widget build(BuildContext context) {
    final a = c.app;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (c.isClaim)
          const Padding(
            padding: EdgeInsets.only(bottom: 14),
            child: InfoBanner(
              icon: Icons.storefront_rounded,
              color: AppColors.primary,
              text: 'We pre-filled this from the existing listing. Correct anything that is out of date.',
            ),
          ),
        TextFormField(
          initialValue: a.name,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Facility name', hintText: 'As written on your signboard'),
          onChanged: (v) => c.update((x) => x.copyWith(name: v)),
        ),
        const SizedBox(height: 18),
        const Text('Category', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
        const SizedBox(height: 8),
        GridView.count(
          padding: EdgeInsets.zero,
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.15,
          children: [
            for (final cat in FacilityCategory.values)
              _CategoryTile(
                category: cat,
                selected: a.category == cat,
                onTap: () => c.update((x) => x.copyWith(
                      category: cat,
                      isEmergencyCapable: _emergencyCats.contains(cat) ? x.isEmergencyCapable : false,
                      services: x.category == cat ? x.services : const [],
                    )),
              ),
          ],
        ),
        if (_emergencyCats.contains(a.category)) ...[
          const SizedBox(height: 10),
          CheckboxListTile(
            value: a.isEmergencyCapable,
            onChanged: (v) => c.update((x) => x.copyWith(isEmergencyCapable: v ?? false)),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: const Text('24-hour emergency unit', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
            subtitle: const Text('You will appear on the Emergency screen for nearby patients'),
          ),
        ],
        const SizedBox(height: 18),
        TextFormField(
          initialValue: a.phone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Phone patients can call', prefixIcon: Icon(Icons.call_rounded)),
          onChanged: (v) => c.update((x) => x.copyWith(phone: v)),
        ),
        const SizedBox(height: 14),
        TextFormField(
          initialValue: a.email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email (optional)', prefixIcon: Icon(Icons.alternate_email_rounded)),
          onChanged: (v) => c.update((x) => x.copyWith(email: v)),
        ),
        const SizedBox(height: 14),
        TextFormField(
          key: ValueKey(a.category),
          initialValue: a.licenceNumber,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(labelText: _licenceLabel(a.category), prefixIcon: const Icon(Icons.badge_rounded)),
          onChanged: (v) => c.update((x) => x.copyWith(licenceNumber: v)),
        ),
        const SizedBox(height: 8),
        const Text('We check this number against the regulator’s register before you go live.', style: TextStyle(fontSize: 12.5)),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.selected, required this.onTap});
  final FacilityCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: selected ? category.color.withValues(alpha: .12) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: selected ? category.color : AppColors.border, width: selected ? 2 : 1),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(category.icon, color: category.color, size: 26),
                const SizedBox(height: 6),
                Text(category.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(fontSize: 12, fontWeight: selected ? FontWeight.w800 : FontWeight.w600, color: AppColors.ink, height: 1.15)),
              ],
            ),
          ),
        ),
      );
}
