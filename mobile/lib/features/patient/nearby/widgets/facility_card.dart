import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/models.dart';

/// Travel time label. Never invents a value: when the routing engine has no
/// pedestrian route the card says so (PRD §5.1).
class TravelTime extends StatelessWidget {
  const TravelTime(this.item, {super.key, this.mode = TravelMode.walk, this.large = false});
  final NearbyFacility item;
  final TravelMode mode;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final minutes = item.minutesFor(mode);
    final walk = mode == TravelMode.walk;
    final text = minutes == null ? 'Walk time unavailable' : '$minutes min ${walk ? 'walk' : 'drive'}';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(walk ? Icons.directions_walk_rounded : Icons.directions_car_rounded,
            size: large ? 18 : 15, color: minutes == null ? AppColors.muted : AppColors.primary),
        const SizedBox(width: 3),
        Text(text,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: large ? 15 : 13,
              color: minutes == null ? AppColors.muted : AppColors.primaryDark,
            )),
      ],
    );
  }
}

class CategoryIcon extends StatelessWidget {
  const CategoryIcon(this.category, {super.key, this.size = 44});
  final FacilityCategory category;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: category.color.withValues(alpha: .12), borderRadius: BorderRadius.circular(size * .3)),
        child: Icon(category.icon, color: category.color, size: size * .52),
      );
}

class FacilityCard extends StatelessWidget {
  const FacilityCard({super.key, required this.item, this.mode = TravelMode.walk, this.compact = false, this.onTap, this.showActions = true});
  final NearbyFacility item;
  final TravelMode mode;
  final bool compact;
  final VoidCallback? onTap;
  final bool showActions;

  @override
  Widget build(BuildContext context) {
    final f = item.facility;
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap ?? () => context.push(Routes.facility(f.id), extra: item),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!compact && f.photos.isNotEmpty)
                  AppImage(f.photos.first, width: 74, height: 74, radius: 14, fallbackIcon: f.category.icon)
                else
                  CategoryIcon(f.category, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(f.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink)),
                          ),
                          if (f.isVerified) const Icon(Icons.verified_rounded, color: AppColors.primary, size: 18),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text('${f.category.label} · ${Fmt.distance(item.distanceMeters)}',
                          style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          TravelTime(item, mode: mode),
                          OpenStatusText(item.openState),
                        ],
                      ),
                      if (!f.isVerified) ...[
                        const SizedBox(height: 6),
                        VerifiedBadge(f.verification),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (showActions && !compact) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  RatingRow(rating: f.rating, count: f.reviewCount),
                  const Spacer(),
                  _MiniAction(icon: Icons.call_rounded, label: 'Call', onTap: () => Launch.call(context, f.phone)),
                  const SizedBox(width: 8),
                  _MiniAction(
                    icon: Icons.directions_rounded,
                    label: 'Go',
                    filled: true,
                    onTap: () => Launch.directions(context, f.location, walking: mode == TravelMode.walk),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({required this.icon, required this.label, required this.onTap, this.filled = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) => Material(
        color: filled ? AppColors.primary : AppColors.mint,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(
              children: [
                Icon(icon, size: 16, color: filled ? Colors.white : AppColors.primaryDark),
                const SizedBox(width: 4),
                Text(label,
                    style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13, color: filled ? Colors.white : AppColors.primaryDark)),
              ],
            ),
          ),
        ),
      );
}
