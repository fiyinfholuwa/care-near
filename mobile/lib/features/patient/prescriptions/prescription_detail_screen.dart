import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../app/session_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import '../nearby/widgets/facility_card.dart';

/// PT-S3: prescription with verifiable QR and the 5 nearest open pharmacies.
class PrescriptionDetailScreen extends StatelessWidget {
  const PrescriptionDetailScreen({super.key, required this.prescriptionId});
  final String prescriptionId;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Prescription'),
          actions: [
            IconButton(
              tooltip: 'Share',
              icon: const Icon(Icons.ios_share_rounded),
              onPressed: () => showSnack(context, 'Share link copied. Pharmacists can verify it with the QR code.'),
            ),
          ],
        ),
        body: AsyncView<Prescription>(
          load: () => context.read<AppDependencies>().prescriptions.getById(prescriptionId),
          builder: (context, rx, _) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _Header(rx: rx),
              const SizedBox(height: 16),
              const SectionHeader('Medicines'),
              for (final item in rx.items) Padding(padding: const EdgeInsets.only(bottom: 10), child: _ItemTile(item: item)),
              const SizedBox(height: 8),
              _QrCard(rx: rx),
              const SizedBox(height: 24),
              const SectionHeader('Get it near you'),
              const Text('The 5 nearest pharmacies open right now.', style: TextStyle(fontSize: 13)),
              const SizedBox(height: 10),
              const _Pharmacies(),
            ],
          ),
        ),
      );
}

class _Header extends StatelessWidget {
  const _Header({required this.rx});
  final Prescription rx;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(gradient: AppColors.heroGradient, borderRadius: BorderRadius.circular(22)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(
                child: Text(rx.diagnosis ?? 'Prescription',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
              ),
              const Pill('Digitally signed', icon: Icons.verified_rounded, color: Colors.white, dense: true),
            ]),
            const SizedBox(height: 14),
            _Line(icon: Icons.medical_services_rounded, text: rx.doctorName),
            _Line(icon: Icons.badge_rounded, text: 'Licence ${rx.doctorLicence}'),
            _Line(icon: Icons.person_rounded, text: 'For ${rx.patientName}'),
            _Line(icon: Icons.schedule_rounded, text: 'Issued ${Fmt.dateLong(rx.issuedAt)}, ${Fmt.time(rx.issuedAt)}'),
          ],
        ),
      );
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(children: [
          Icon(icon, size: 15, color: Colors.white70),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 13.5))),
        ]),
      );
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item});
  final PrescriptionItem item;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.mint,
              child: Icon(Icons.medication_rounded, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.drug, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                  const SizedBox(height: 4),
                  Text('${item.dose} · ${item.frequency}', style: const TextStyle(fontSize: 13)),
                  Text('For ${item.durationDays} day${item.durationDays == 1 ? '' : 's'}', style: const TextStyle(fontSize: 13)),
                  if (item.instructions != null) ...[
                    const SizedBox(height: 6),
                    Pill(item.instructions!, icon: Icons.info_outline_rounded, color: AppColors.info, dense: true),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
}

class _QrCard extends StatelessWidget {
  const _QrCard({required this.rx});
  final Prescription rx;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            QrImageView(
              data: rx.qrPayload,
              size: 200,
              eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.ink),
              dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: AppColors.ink),
            ),
            const SizedBox(height: 10),
            Text(rx.code,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 2, color: AppColors.ink)),
            const SizedBox(height: 6),
            const Text(
              'Pharmacist scans to verify prescription and doctor licence',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13),
            ),
          ],
        ),
      );
}

class _Pharmacies extends StatelessWidget {
  const _Pharmacies();

  @override
  Widget build(BuildContext context) {
    final origin = context.read<SessionController>().location.point;
    return AsyncView<List<NearbyFacility>>(
      load: () => context.read<AppDependencies>().facilities.nearestOpenPharmacies(origin, limit: 5),
      loading: const SkeletonList(count: 2, height: 120),
      builder: (context, list, _) {
        if (list.isEmpty) {
          return const InfoBanner(
            icon: Icons.nights_stay_rounded,
            color: AppColors.amber,
            text: 'No pharmacies are open near you right now. Try again later or widen your search on the map.',
          );
        }
        return Column(
          children: [
            for (final n in list) Padding(padding: const EdgeInsets.only(bottom: 10), child: FacilityCard(item: n)),
          ],
        );
      },
    );
  }
}
