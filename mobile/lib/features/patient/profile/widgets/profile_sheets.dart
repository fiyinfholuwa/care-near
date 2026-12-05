import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/models.dart';
import '../../../../di/app_dependencies.dart';

Future<void> _sheet(BuildContext context, String title, Widget Function(BuildContext) body) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * .85),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(ctx).bottom + 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 14),
              body(ctx),
            ],
          ),
        ),
      ),
    );

void showPlansSheet(BuildContext context, List<SubscriptionPlan> plans) => _sheet(
      context,
      'Plans',
      (ctx) => Column(
        children: [
          const InfoBanner(
            icon: Icons.near_me_rounded,
            color: AppColors.primary,
            text: 'Finding nearby care is always free.',
          ),
          const SizedBox(height: 12),
          for (final p in plans)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                color: p.id == 'family' ? AppColors.mint.withValues(alpha: .5) : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(child: Text(p.name, style: Theme.of(ctx).textTheme.titleMedium)),
                      Text(p.pricePerMonth == 0 ? 'Free' : '${Fmt.money(p.pricePerMonth)}/mo',
                          style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primaryDark, fontSize: 16)),
                    ]),
                    const SizedBox(height: 8),
                    for (final perk in p.perks)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(children: [
                          const Icon(Icons.check_circle_rounded, size: 16, color: AppColors.success),
                          const SizedBox(width: 6),
                          Expanded(child: Text(perk, style: const TextStyle(fontSize: 13))),
                        ]),
                      ),
                    if (p.pricePerMonth > 0) ...[
                      const SizedBox(height: 8),
                      FilledButton(
                        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                        onPressed: () {
                          Navigator.pop(ctx);
                          showSnack(context, 'Plans launch in Phase 2. We will let you know.');
                        },
                        child: const Text('Subscribe'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );

void showEmergencyContactsSheet(BuildContext context) => _sheet(
      context,
      'Emergency contacts',
      (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('They receive a live-location link when you use Emergency and choose to share.', style: TextStyle(fontSize: 13)),
          const SizedBox(height: 8),
          AsyncView<List<EmergencyContact>>(
            load: () => ctx.read<AppDependencies>().profile.emergencyContacts(),
            builder: (_, list, _) => Column(
              children: [
                for (final c in list)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Avatar(name: c.name, size: 42),
                    title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${c.relation} · ${c.phone}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.call_rounded, color: AppColors.primary),
                      onPressed: () => Launch.call(context, c.phone),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => showSnack(context, 'Add contact is available when the backend is live.'),
            icon: const Icon(Icons.person_add_alt_rounded),
            label: const Text('Add contact'),
          ),
        ],
      ),
    );

void showLanguageSheet(BuildContext context) {
  const langs = ['English', 'Pidgin', 'Yoruba', 'Igbo', 'Hausa', 'French'];
  _sheet(
    context,
    'Language',
    (ctx) => Column(
      children: [
        for (final l in langs)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l, style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: l == 'English'
                ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
                : const Pill('Coming soon', color: AppColors.muted, dense: true),
            onTap: () {
              Navigator.pop(ctx);
              if (l != 'English') showSnack(context, '$l is coming soon.');
            },
          ),
      ],
    ),
  );
}

void showPrivacySheet(BuildContext context) => _sheet(
      context,
      'Privacy & data',
      (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your records are encrypted, never sold, and shared only with your consent (NDPA 2023).',
            style: TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.download_rounded, color: AppColors.primary),
            title: const Text('Export my data', style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text('We email a copy within 72 hours'),
            onTap: () {
              Navigator.pop(ctx);
              showSnack(context, 'Export requested. We will email you a download link.');
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.delete_forever_rounded, color: AppColors.emergency),
            title: const Text('Delete my account', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.emergency)),
            subtitle: const Text('Permanently removes your profile and records'),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: ctx,
                builder: (d) => AlertDialog(
                  title: const Text('Delete account?'),
                  content: const Text(
                    'This removes your profile, family profiles and health records. '
                    'Prescriptions are kept for the period the law requires. This cannot be undone.',
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Keep account')),
                    TextButton(
                      onPressed: () => Navigator.pop(d, true),
                      child: const Text('Delete', style: TextStyle(color: AppColors.emergency)),
                    ),
                  ],
                ),
              );
              if (ok == true && ctx.mounted) {
                Navigator.pop(ctx);
                showSnack(context, 'Deletion requested. We will confirm by SMS.');
              }
            },
          ),
        ],
      ),
    );

void showFaqSheet(BuildContext context) {
  const faqs = [
    ('Is CareNear a replacement for emergency care?', 'No. In an emergency, use the Emergency button or call your local emergency number.'),
    ('Are the doctors real and licensed?', 'Yes. We verify licence numbers and credentials before any doctor takes a consultation.'),
    ('Can I get a prescription?', 'Yes, where a doctor judges it appropriate. You can then see the nearest pharmacies.'),
    ('What if my network is poor?', 'The call automatically switches from video to audio or chat.'),
    ('Is my information private?', 'Yes. Your data is encrypted and only shared with your consent.'),
  ];
  _sheet(
    context,
    'FAQs',
    (ctx) => Column(
      children: [
        for (final f in faqs)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: 12),
            shape: const Border(),
            title: Text(f.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
            children: [Align(alignment: Alignment.centerLeft, child: Text(f.$2))],
          ),
      ],
    ),
  );
}

void showReportProblemSheet(BuildContext context) {
  final controller = TextEditingController();
  _sheet(
    context,
    'Report a problem',
    (ctx) => Column(
      children: [
        TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'Tell us what went wrong'),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () {
            Navigator.pop(ctx);
            showSnack(context, 'Thanks. Support will reply within 5 minutes.');
          },
          child: const Text('Send'),
        ),
      ],
    ),
  ).whenComplete(controller.dispose);
}
