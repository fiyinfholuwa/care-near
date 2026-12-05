import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/models.dart';

class DoctorCard extends StatelessWidget {
  const DoctorCard({super.key, required this.doctor});
  final Doctor doctor;

  String get _availability {
    if (doctor.isOnline) return 'Online now';
    final next = doctor.nextAvailable;
    if (next == null) return 'Book a slot';
    final mins = next.difference(DateTime.now()).inMinutes;
    return mins < 60 ? 'Available in $mins min' : 'Next: ${Fmt.time(next)}';
  }

  @override
  Widget build(BuildContext context) => AppCard(
        onTap: () => context.push(Routes.doctor(doctor.id)),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Hero(
              tag: 'doc-${doctor.id}',
              child: Stack(
                children: [
                  AppImage(doctor.photoUrl, width: 76, height: 86, radius: 14, fallbackIcon: Icons.person_rounded),
                  if (doctor.isOnline)
                    Positioned(
                      left: 6,
                      top: 6,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(doctor.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink)),
                      ),
                      const SizedBox(width: 4),
                      if (doctor.isVerified) const Icon(Icons.verified_rounded, size: 16, color: AppColors.primary),
                    ],
                  ),
                  Text('${doctor.specialty} · ${doctor.yearsExperience} yrs',
                      style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      RatingRow(rating: doctor.rating, count: doctor.reviewCount),
                      const SizedBox(width: 10),
                      Text(Fmt.money(doctor.fee),
                          style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Pill(_availability,
                      dense: true,
                      icon: doctor.isOnline ? Icons.bolt_rounded : Icons.schedule_rounded,
                      color: doctor.isOnline ? AppColors.success : AppColors.inkSoft),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      );
}
