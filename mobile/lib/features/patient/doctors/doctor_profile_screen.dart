import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

/// PRD §5.2 doctor profile: photo, specialty, qualifications, experience,
/// registration status, fee, slots, consultation options, ratings.
class DoctorProfileScreen extends StatelessWidget {
  const DoctorProfileScreen({super.key, required this.doctorId});
  final String doctorId;

  @override
  Widget build(BuildContext context) {
    final repo = context.read<AppDependencies>().doctors;
    return Scaffold(
      body: AsyncView<(Doctor, List<Review>)>(
        load: () async => (await repo.getById(doctorId), await repo.reviews(doctorId)),
        builder: (context, data, _) => _Body(doctor: data.$1, reviews: data.$2),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.doctor, required this.reviews});
  final Doctor doctor;
  final List<Review> reviews;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 330,
              pinned: true,
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(tag: 'doc-${doctor.id}', child: AppImage(doctor.photoUrl, fallbackIcon: Icons.person_rounded)),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x66000000), Colors.transparent, Color(0xE60F172A)],
                          stops: [0, .45, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (doctor.isOnline) const Pill('Online now', filled: true, color: AppColors.success, icon: Icons.bolt_rounded, dense: true),
                          const SizedBox(height: 8),
                          Row(children: [
                            Flexible(
                              child: Text(doctor.name, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
                            ),
                            const SizedBox(width: 6),
                            if (doctor.isVerified) const Icon(Icons.verified_rounded, color: AppColors.accent),
                          ]),
                          Text(doctor.specialty, style: const TextStyle(color: Colors.white70, fontSize: 15)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              sliver: SliverList.list(children: [
                Row(children: [
                  _Stat(value: doctor.rating.toStringAsFixed(1), label: '${doctor.reviewCount} reviews', icon: Icons.star_rounded, color: AppColors.amber),
                  _Stat(value: '${doctor.yearsExperience} yrs', label: 'Experience', icon: Icons.workspace_premium_rounded, color: AppColors.info),
                  _Stat(value: '${(doctor.consultCount / 100).floor() / 10}k', label: 'Consults', icon: Icons.forum_rounded, color: AppColors.primary),
                ]),
                const SizedBox(height: 16),
                InfoBanner(
                  icon: Icons.verified_user_rounded,
                  color: AppColors.primary,
                  text: 'Licence ${doctor.licenceNumber} verified with the Medical and Dental Council of Nigeria.',
                ),
                const SizedBox(height: 20),
                const SectionHeader('About'),
                Text(doctor.bio, style: const TextStyle(height: 1.5)),
                const SizedBox(height: 16),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final q in doctor.qualifications) Pill(q, color: AppColors.info, icon: Icons.school_rounded),
                  for (final l in doctor.languages) Pill(l, color: AppColors.inkSoft, icon: Icons.translate_rounded),
                ]),
                const SizedBox(height: 20),
                const SectionHeader('Consultation options'),
                Row(children: [
                  for (final c in doctor.channels)
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                        child: Column(children: [
                          Icon(c.icon, color: AppColors.primary),
                          const SizedBox(height: 6),
                          Text(c.label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ink)),
                        ]),
                      ),
                    ),
                ]),
                const SizedBox(height: 8),
                const Text('Includes 72 hours of free follow-up chat.', style: TextStyle(fontSize: 12.5)),
                const SizedBox(height: 20),
                SectionHeader('Reviews', action: '${doctor.reviewCount} total'),
                for (final r in reviews)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Text(r.author, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
                          const Spacer(),
                          for (var i = 0; i < 5; i++)
                            Icon(Icons.star_rounded, size: 16, color: i < r.stars ? AppColors.amber : AppColors.border),
                        ]),
                        const SizedBox(height: 6),
                        Text(r.text),
                        const SizedBox(height: 4),
                        Text(Fmt.relative(r.date), style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
                      ]),
                    ),
                  ),
              ]),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.border))),
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Consultation fee', style: TextStyle(fontSize: 12)),
                    Text(Fmt.money(doctor.fee), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.ink)),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => context.push(Routes.book(doctor.id)),
                    icon: const Icon(Icons.event_available_rounded),
                    label: const Text('Book appointment'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.icon, required this.color});
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: color.withValues(alpha: .08), borderRadius: BorderRadius.circular(16)),
          child: Column(children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink)),
            Text(label, style: const TextStyle(fontSize: 11.5)),
          ]),
        ),
      );
}
