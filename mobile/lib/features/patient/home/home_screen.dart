import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../app/session_controller.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import '../nearby/nearby_screen.dart';
import '../nearby/widgets/facility_card.dart';

/// PRD §8.1 Home: search, quick actions, mini map with nearest places,
/// upcoming appointments, health tips.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<NearbyResult>? _nearby;
  Future<List<Appointment>>? _appointments;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final deps = context.read<AppDependencies>();
    final session = context.read<SessionController>();
    if (!session.hasLocation) await session.locate();
    if (!mounted) return;
    setState(() {
      _nearby = deps.facilities.nearby(NearbyQuery(origin: session.location.point, radiusMinutes: 10, limit: 6));
      _appointments = deps.appointments.list();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final user = session.user;
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _Header(name: user?.firstName ?? 'there', avatar: user?.avatarUrl, place: session.location.label)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
              sliver: SliverList.list(children: [
                const _QuickActions(),
                const SizedBox(height: 22),
                SectionHeader('Near you now', action: 'Open map', onAction: () => context.go(Routes.nearby)),
                _NearbyPreview(future: _nearby),
                const SizedBox(height: 22),
                _UpcomingAppointment(future: _appointments),
                const SizedBox(height: 22),
                const SectionHeader('Health tips'),
              ]),
            ),
            SliverToBoxAdapter(child: _Tips(tips: context.read<AppDependencies>().profile.healthTips)),
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.avatar, required this.place});
  final String name;
  final String? avatar;
  final String place;

  String get _greeting {
    final h = DateTime.now().hour;
    return h < 12 ? 'Good morning' : h < 17 ? 'Good afternoon' : 'Good evening';
  }

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          gradient: AppColors.heroGradient,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        ),
        padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 14, 20, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(onTap: () => context.go(Routes.profile), child: Avatar(name: name, url: avatar, size: 44)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$_greeting, $name', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                      Row(children: [
                        const Icon(Icons.location_on_rounded, color: Colors.white70, size: 14),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(place,
                              overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                        ),
                      ]),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  style: IconButton.styleFrom(backgroundColor: Colors.white24, foregroundColor: Colors.white),
                  onPressed: () => context.push(Routes.notifications),
                  icon: const Badge(smallSize: 8, child: Icon(Icons.notifications_none_rounded)),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => context.go(Routes.nearby),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  child: Row(children: [
                    Icon(Icons.search_rounded, color: AppColors.primary),
                    SizedBox(width: 10),
                    Expanded(child: Text('Search pharmacy, drug, X-ray…', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.muted))),
                  ]),
                ),
              ),
            ),
          ],
        ),
      );
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.video_call_rounded, 'Talk to a\ndoctor', AppColors.primary, () => context.push(Routes.triage)),
      (Icons.local_pharmacy_rounded, 'Find a\npharmacy', const Color(0xFF0891B2), () => NearbyScreen.open(context, FacilityCategory.pharmacy)),
      (Icons.local_hospital_rounded, 'Find a\nhospital', AppColors.info, () => NearbyScreen.open(context, FacilityCategory.hospital)),
      (Icons.emergency_rounded, 'Emergency', AppColors.emergency, () => context.push(Routes.emergency)),
    ];
    return Column(
      children: [
        Row(
          children: [
            for (final a in actions)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _ActionTile(icon: a.$1, label: a.$2, color: a.$3, onTap: a.$4),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _ChipLink(icon: Icons.receipt_long_rounded, label: 'Prescriptions', onTap: () => context.push(Routes.prescriptions))),
          const SizedBox(width: 8),
          Expanded(child: _ChipLink(icon: Icons.person_search_rounded, label: 'All doctors', onTap: () => context.push(Routes.doctors))),
          const SizedBox(width: 8),
          Expanded(child: _ChipLink(icon: Icons.folder_shared_rounded, label: 'Records', onTap: () => context.push(Routes.records))),
        ]),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.label, required this.color, required this.onTap});
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color == AppColors.emergency ? AppColors.emergency.withValues(alpha: .35) : AppColors.border),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: color.withValues(alpha: .12), shape: BoxShape.circle),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(height: 8),
                Text(label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ink, height: 1.2)),
              ],
            ),
          ),
        ),
      );
}

class _ChipLink extends StatelessWidget {
  const _ChipLink({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.mint.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: AppColors.primaryDark),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primaryDark)),
                ),
              ],
            ),
          ),
        ),
      );
}

class _NearbyPreview extends StatelessWidget {
  const _NearbyPreview({required this.future});
  final Future<NearbyResult>? future;

  @override
  Widget build(BuildContext context) => FutureBuilder<NearbyResult>(
        future: future,
        builder: (context, snap) {
          if (!snap.hasData) {
            return Container(
              height: 170,
              decoration: BoxDecoration(color: AppColors.border.withValues(alpha: .5), borderRadius: BorderRadius.circular(20)),
            );
          }
          final items = snap.data!.items;
          final origin = context.read<SessionController>().location.point;
          return Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  height: 170,
                  child: IgnorePointer(
                    child: FlutterMap(
                      options: MapOptions(initialCenter: LatLng(origin.lat, origin.lng), initialZoom: 15.4),
                      children: [
                        TileLayer(urlTemplate: AppConfig.mapTileUrl, userAgentPackageName: AppConfig.mapUserAgent),
                        MarkerLayer(markers: [
                          Marker(
                            point: LatLng(origin.lat, origin.lng),
                            width: 22,
                            height: 22,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.info,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                              ),
                            ),
                          ),
                          for (final n in items)
                            Marker(
                              point: LatLng(n.facility.location.lat, n.facility.location.lng),
                              width: 30,
                              height: 30,
                              child: CircleAvatar(
                                backgroundColor: n.facility.category.color,
                                child: Icon(n.facility.category.icon, size: 16, color: Colors.white),
                              ),
                            ),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 118,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (_, i) => SizedBox(width: 280, child: FacilityCard(item: items[i], compact: true)),
                ),
              ),
            ],
          );
        },
      );
}

class _UpcomingAppointment extends StatelessWidget {
  const _UpcomingAppointment({required this.future});
  final Future<List<Appointment>>? future;

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Appointment>>(
        future: future,
        builder: (context, snap) {
          final next = snap.data?.where((a) => a.status.isUpcoming && a.start.isAfter(DateTime.now())).firstOrNull;
          if (next == null) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader('Upcoming', action: 'See all', onAction: () => context.go(Routes.appointments)),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: [
                    Avatar(name: next.doctor.name, url: next.doctor.photoUrl, size: 50),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(next.doctor.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                          Text(next.doctor.specialty, style: const TextStyle(color: Colors.white60, fontSize: 12.5)),
                          const SizedBox(height: 8),
                          Row(children: [
                            const Icon(Icons.schedule_rounded, color: AppColors.accent, size: 16),
                            const SizedBox(width: 4),
                            Text(Fmt.dateTime(next.start),
                                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                          ]),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                      child: Icon(next.channel.icon, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );
}

class _Tips extends StatelessWidget {
  const _Tips({required this.tips});
  final List<HealthTip> tips;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 190,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: tips.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, i) {
            final t = tips[i];
            return ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                width: 260,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppImage(t.imageUrl),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0xDD0F172A)],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Pill(t.tag, filled: true, color: AppColors.primary, dense: true),
                          const SizedBox(height: 6),
                          Text(t.title,
                              maxLines: 2,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                          const SizedBox(height: 2),
                          Text(t.body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
}
