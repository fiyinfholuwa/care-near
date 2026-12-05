import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/session_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

/// Doctor's own profile tab (named to avoid clashing with the patient-facing
/// DoctorProfileScreen).
class DoctorProfileTabScreen extends StatelessWidget {
  const DoctorProfileTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final practice = context.read<AppDependencies>().practice;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: AsyncView<DoctorPracticeProfile>(
        load: practice.profile,
        builder: (context, p, _) {
          final d = p.doctor;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              _Header(doctor: d),
              const SizedBox(height: 16),
              _VerificationCard(step: p.verificationStep),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('About', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
                    const SizedBox(height: 6),
                    Text(d.bio, style: const TextStyle(height: 1.45)),
                    const SizedBox(height: 14),
                    _Info(Icons.payments_rounded, 'Consultation fee', '${Fmt.money(d.fee)} (within admin fee band)'),
                    _Info(Icons.translate_rounded, 'Languages', d.languages.join(', ')),
                    _Info(Icons.school_rounded, 'Qualifications', d.qualifications.join(' · ')),
                    _Info(Icons.timer_rounded, 'Slot length', '${p.slotMinutes} minutes'),
                    _Info(Icons.workspace_premium_rounded, 'Experience', '${d.yearsExperience} years · ${d.consultCount} consults'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _SettingRow(Icons.edit_rounded, 'Edit profile & fees'),
                    _SettingRow(Icons.folder_shared_rounded, 'Credentials & documents'),
                    _SettingRow(Icons.account_balance_rounded, 'Bank details'),
                    _SettingRow(Icons.notifications_rounded, 'Notifications'),
                    _SettingRow(Icons.reviews_rounded, 'Reviews (${d.reviewCount})'),
                    _SettingRow(Icons.support_agent_rounded, 'Support & quality'),
                    _SettingRow(Icons.policy_rounded, 'Telemedicine guidelines'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.emergency),
                onPressed: () => context.read<SessionController>().logout(),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Log out'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.doctor});
  final Doctor doctor;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Row(
          children: [
            Avatar(name: doctor.name, url: doctor.photoUrl, size: 72),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(doctor.name, style: Theme.of(context).textTheme.titleLarge),
                  Text(doctor.specialty),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      VerifiedBadge(doctor.isVerified ? VerificationStatus.verified : VerificationStatus.pending),
                      Text(doctor.licenceNumber, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.inkSoft)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  RatingRow(rating: doctor.rating, count: doctor.reviewCount),
                ],
              ),
            ),
          ],
        ),
      );
}

class _VerificationCard extends StatelessWidget {
  const _VerificationCard({required this.step});
  final DoctorVerificationStep step;

  static const _labels = {
    DoctorVerificationStep.applied: ('Application submitted', 'Personal details, specialty and documents'),
    DoctorVerificationStep.documentsReviewed: ('Documents reviewed', 'ID, certificates and selfie checked'),
    DoctorVerificationStep.licenceVerified: ('Licence verified', 'Checked against the MDCN register'),
    DoctorVerificationStep.trainingCompleted: ('Training completed', 'Platform use, etiquette and privacy'),
    DoctorVerificationStep.live: ('Live', 'You can go online and take consults'),
  };

  @override
  Widget build(BuildContext context) {
    final current = step.index;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: Text('Verification', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink))),
              Pill(step == DoctorVerificationStep.live ? 'Complete' : 'In progress',
                  color: step == DoctorVerificationStep.live ? AppColors.success : AppColors.amber, dense: true),
            ],
          ),
          const SizedBox(height: 12),
          for (final s in DoctorVerificationStep.values)
            _StepRow(
              title: _labels[s]!.$1,
              subtitle: _labels[s]!.$2,
              done: s.index <= current,
              isLast: s == DoctorVerificationStep.values.last,
            ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.title, required this.subtitle, required this.done, required this.isLast});
  final String title;
  final String subtitle;
  final bool done;
  final bool isLast;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: done ? AppColors.primary : AppColors.border,
                  child: Icon(done ? Icons.check_rounded : Icons.circle_outlined, size: 14, color: Colors.white),
                ),
                if (!isLast) Expanded(child: Container(width: 2, color: done ? AppColors.primary : AppColors.border)),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: done ? AppColors.ink : AppColors.muted)),
                    Text(subtitle, style: const TextStyle(fontSize: 12.5)),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}

class _Info extends StatelessWidget {
  const _Info(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  Text(value, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _SettingRow extends StatelessWidget {
  const _SettingRow(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        onTap: () => showSnack(context, '$label – coming soon in the demo'),
      );
}
