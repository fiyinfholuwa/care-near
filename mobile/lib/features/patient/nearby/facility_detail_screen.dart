import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../app/session_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/geo.dart';
import '../../../core/utils/launchers.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import 'widgets/facility_card.dart';

/// GEO-4: photos, hours, phone, address, services, rating, verified badge,
/// directions, call, share, save and report.
class FacilityDetailScreen extends StatelessWidget {
  const FacilityDetailScreen({super.key, required this.facilityId, this.nearby});
  final String facilityId;
  final NearbyFacility? nearby;

  @override
  Widget build(BuildContext context) {
    if (nearby != null) return _Body(item: nearby!);
    final origin = context.read<SessionController>().location.point;
    return Scaffold(
      body: AsyncView<Facility>(
        load: () => context.read<AppDependencies>().facilities.getById(facilityId),
        builder: (_, f, _) {
          final d = Geo.haversineMeters(origin, f.location);
          return _Body(
            item: NearbyFacility(
              facility: f,
              distanceMeters: d,
              walkMinutes: f.routable ? Geo.walkMinutes(d) : null,
              driveMinutes: Geo.driveMinutes(d),
              openState: f.openStateAt(DateTime.now()),
            ),
          );
        },
      ),
    );
  }
}

class _Body extends StatefulWidget {
  const _Body({required this.item});
  final NearbyFacility item;

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  bool _saved = false;
  int _photo = 0;

  @override
  void initState() {
    super.initState();
    context.read<AppDependencies>().facilities.savedIds().then((ids) {
      if (mounted) setState(() => _saved = ids.contains(widget.item.facility.id));
    });
  }

  Future<void> _toggleSave() async {
    await context.read<AppDependencies>().facilities.toggleSaved(widget.item.facility.id);
    if (!mounted) return;
    setState(() => _saved = !_saved);
    showSnack(context, _saved ? 'Saved to your places' : 'Removed from saved places');
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.item.facility;
    final item = widget.item;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: AppColors.primaryDark,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                onPressed: _toggleSave,
                icon: Icon(_saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
              ),
              IconButton(
                onPressed: () => showSnack(context, 'Link copied: carenear.ng/f/${f.id}'),
                icon: const Icon(Icons.ios_share_rounded),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    itemCount: f.photos.isEmpty ? 1 : f.photos.length,
                    onPageChanged: (i) => setState(() => _photo = i),
                    itemBuilder: (_, i) => AppImage(f.photos.isEmpty ? null : f.photos[i], fallbackIcon: f.category.icon),
                  ),
                  const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x99000000), Colors.transparent, Color(0x66000000)],
                        ),
                      ),
                    ),
                  ),
                  if (f.photos.length > 1)
                    Positioned(
                      bottom: 14,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < f.photos.length; i++)
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: i == _photo ? 18 : 6,
                              height: 6,
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: i == _photo ? 1 : .6), borderRadius: BorderRadius.circular(4)),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 120),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    CategoryIcon(f.category, size: 40),
                    const SizedBox(width: 10),
                    Text(f.category.label, style: TextStyle(color: f.category.color, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    VerifiedBadge(f.verification, dense: false),
                  ],
                ),
                const SizedBox(height: 12),
                Text(f.name, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 6),
                Row(children: [
                  RatingRow(rating: f.rating, count: f.reviewCount),
                  const SizedBox(width: 12),
                  OpenStatusText(item.openState),
                ]),
                const SizedBox(height: 16),
                _TravelStrip(item: item),
                if (!f.isVerified) ...[
                  const SizedBox(height: 12),
                  InfoBanner(
                    color: AppColors.amber,
                    icon: Icons.info_outline_rounded,
                    text: f.verification == VerificationStatus.pending
                        ? 'This listing is being verified by our team. Details may change.'
                        : 'This listing has not been verified yet. Call ahead before you go.',
                  ),
                ],
                const SizedBox(height: 20),
                _InfoRow(icon: Icons.place_rounded, title: f.address, subtitle: f.landmark),
                _InfoRow(icon: Icons.call_rounded, title: f.phone, onTap: () => Launch.call(context, f.phone)),
                _InfoRow(
                  icon: Icons.verified_user_rounded,
                  title: 'Last verified ${Fmt.relative(f.lastVerified)}',
                  subtitle: f.licenceNumber == null ? null : 'Licence ${f.licenceNumber}',
                ),
                const SizedBox(height: 16),
                const SectionHeader('Services'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (final s in f.services) Chip(label: Text(s), visualDensity: VisualDensity.compact)],
                ),
                const SizedBox(height: 20),
                const SectionHeader('Opening hours'),
                _HoursTable(facility: f),
                if (f.paymentMethods.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const SectionHeader('Payment accepted'),
                  Text(f.paymentMethods.join(' · ')),
                ],
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () => context.push(Routes.report(f.id), extra: f.name),
                  icon: const Icon(Icons.flag_outlined),
                  label: const Text('Report wrong information'),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Launch.call(context, f.phone),
                  icon: const Icon(Icons.call_rounded),
                  label: const Text('Call'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: () => Launch.directions(context, f.location),
                  icon: const Icon(Icons.directions_rounded),
                  label: const Text('Directions'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TravelStrip extends StatelessWidget {
  const _TravelStrip({required this.item});
  final NearbyFacility item;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.mint.withValues(alpha: .55), borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Expanded(child: TravelTime(item, large: true)),
            Expanded(child: TravelTime(item, mode: TravelMode.drive, large: true)),
            Text(Fmt.distance(item.distanceMeters), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.inkSoft)),
          ],
        ),
      );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.title, this.subtitle, this.onTap});
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink)),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right_rounded),
      );
}

class _HoursTable extends StatelessWidget {
  const _HoursTable({required this.facility});
  final Facility facility;

  static const _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  @override
  Widget build(BuildContext context) {
    if (facility.is24h) {
      return const Pill('Open 24 hours, every day', icon: Icons.schedule_rounded, color: AppColors.success);
    }
    final today = DateTime.now().weekday;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Column(
        children: [
          for (var d = 1; d <= 7; d++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(_days[d - 1],
                        style: TextStyle(fontWeight: d == today ? FontWeight.w800 : FontWeight.w500, color: AppColors.ink)),
                  ),
                  Text(
                    () {
                      final h = facility.hours.where((h) => h.weekday == d).firstOrNull;
                      return h == null ? 'Closed' : '${Fmt.clock(h.openMinute)} – ${Fmt.clock(h.closeMinute)}';
                    }(),
                    style: TextStyle(fontWeight: d == today ? FontWeight.w800 : FontWeight.w500),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
