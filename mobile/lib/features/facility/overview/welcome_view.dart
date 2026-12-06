import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../app/session_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/mock/mock_data.dart';
import '../../../data/models/models.dart';

/// Shown before a representative has started onboarding.
class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key, required this.onChanged});
  final Future<void> Function() onChanged;

  Future<void> _start(BuildContext context, ApplicationKind kind) async {
    await context.push(Routes.facOnboarding, extra: kind);
    await onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<SessionController>().user?.firstName ?? 'there';
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        SizedBox(
          height: 280,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppImage(Img.pharmacy),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.primaryDark.withValues(alpha: .55), AppColors.primaryDark.withValues(alpha: .95)],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('Welcome, $name', style: const TextStyle(color: Colors.white70, fontSize: 15)),
                    const SizedBox(height: 6),
                    const Text('Get your facility\non CareNear',
                        style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, height: 1.1, letterSpacing: -.5)),
                    const SizedBox(height: 10),
                    const Text('Be found by people within a 5-minute walk who need you right now.',
                        style: TextStyle(color: Colors.white, fontSize: 14.5, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _EntryCard(
                icon: Icons.add_business_rounded,
                title: 'Register a new facility',
                body: 'Pharmacy, hospital, clinic, lab and more. About 10 minutes.',
                primary: true,
                onTap: () => _start(context, ApplicationKind.newListing),
              ),
              const SizedBox(height: 12),
              _EntryCard(
                icon: Icons.storefront_rounded,
                title: 'Claim an existing listing',
                body: 'Already on our map? Take ownership and keep it accurate.',
                onTap: () => _start(context, ApplicationKind.claim),
              ),
              const SizedBox(height: 26),
              const SectionHeader('How it works'),
              const _HowStep(n: 1, icon: Icons.person_add_alt_1_rounded, title: 'Create your account', body: 'Done – you are signed in as a facility representative.', done: true),
              const _HowStep(n: 2, icon: Icons.edit_location_alt_rounded, title: 'Add details & location', body: 'Services, opening hours and a precise pin on your entrance.'),
              const _HowStep(n: 3, icon: Icons.upload_file_rounded, title: 'Upload licences', body: 'PCN, HEFAMAA, MDCN or MLSCN documents depending on your category.'),
              const _HowStep(n: 4, icon: Icons.verified_rounded, title: 'We verify & publish', body: 'Usually within 72 hours. You then appear with the Verified badge.', last: true),
              const SizedBox(height: 10),
              const InfoBanner(
                icon: Icons.volunteer_activism_rounded,
                color: AppColors.primary,
                text: 'Free listing. Paying for a plan never buys the verified badge.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.icon, required this.title, required this.body, required this.onTap, this.primary = false});
  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) => Material(
        color: primary ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: primary ? null : Border.all(color: AppColors.border),
            ),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: primary ? Colors.white24 : AppColors.mint, borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, color: primary ? Colors.white : AppColors.primary, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: primary ? Colors.white : AppColors.ink)),
                  const SizedBox(height: 3),
                  Text(body, style: TextStyle(fontSize: 13, color: primary ? Colors.white70 : AppColors.inkSoft, height: 1.3)),
                ]),
              ),
              Icon(Icons.arrow_forward_rounded, color: primary ? Colors.white : AppColors.primary),
            ]),
          ),
        ),
      );
}

class _HowStep extends StatelessWidget {
  const _HowStep({required this.n, required this.icon, required this.title, required this.body, this.done = false, this.last = false});
  final int n;
  final IconData icon;
  final String title;
  final String body;
  final bool done;
  final bool last;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: done ? AppColors.success : AppColors.mint,
                child: Icon(done ? Icons.check_rounded : icon, size: 18, color: done ? Colors.white : AppColors.primary),
              ),
              if (!last) Expanded(child: Container(width: 2, margin: const EdgeInsets.symmetric(vertical: 4), color: AppColors.border)),
            ]),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 18, top: 2),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('$n. $title', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                  const SizedBox(height: 2),
                  Text(body, style: const TextStyle(fontSize: 13, height: 1.35)),
                ]),
              ),
            ),
          ],
        ),
      );
}
