import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/session_controller.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/launchers.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import '../nearby/widgets/facility_card.dart';

/// GEO-S2 / PT-S1 red flag: nearest emergency-capable facility with a call
/// button and directions, plus live-location sharing with a contact.
class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key, this.guidance});

  /// Red-flag first-aid steps from triage, shown before anything else.
  final List<String>? guidance;

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  late final Future<List<NearbyFacility>> _nearest;
  late final Future<List<EmergencyContact>> _contacts;
  String? _sharedLink;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    final deps = context.read<AppDependencies>();
    _nearest = deps.facilities.nearestEmergency(context.read<SessionController>().location.point);
    _contacts = deps.profile.emergencyContacts();
  }

  Future<void> _shareLocation(EmergencyContact contact) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Share live location?'),
        content: Text('${contact.name} will get a link to follow your location for the next 60 minutes.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Share')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _sharing = true);
    try {
      final link = await context.read<AppDependencies>().profile.shareLiveLocation(context.read<SessionController>().location.point);
      if (!mounted) return;
      setState(() => _sharedLink = link);
      Launch.whatsapp(context, contact.phone, 'I need help. Follow my live location on CareNear: $link');
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFFFF5F5),
        appBar: AppBar(
          backgroundColor: const Color(0xFFFFF5F5),
          title: const Text('Emergency'),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            _CallCard(onCall: () => Launch.call(context, AppConfig.emergencyNumber)),
            if (widget.guidance != null && widget.guidance!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _Guidance(steps: widget.guidance!),
            ],
            const SizedBox(height: 20),
            const SectionHeader('Nearest emergency facilities'),
            FutureBuilder<List<NearbyFacility>>(
              future: _nearest,
              builder: (context, snap) {
                if (!snap.hasData) return const SkeletonList(count: 2, height: 150);
                final list = snap.data!;
                if (list.isEmpty) {
                  return const InfoBanner(text: 'No emergency facility found near you. Call 112 now.', color: AppColors.emergency);
                }
                return Column(
                  children: [
                    _NearestHero(item: list.first),
                    for (final n in list.skip(1))
                      Padding(padding: const EdgeInsets.only(top: 10), child: FacilityCard(item: n, mode: TravelMode.drive)),
                  ],
                );
              },
            ),
            const SizedBox(height: 22),
            const SectionHeader('Share my live location'),
            if (_sharedLink != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InfoBanner(icon: Icons.check_circle_rounded, color: AppColors.success, text: 'Live location shared: $_sharedLink'),
              ),
            FutureBuilder<List<EmergencyContact>>(
              future: _contacts,
              builder: (context, snap) => Column(
                children: [
                  for (final c in snap.data ?? const <EmergencyContact>[])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppCard(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Row(
                          children: [
                            Avatar(name: c.name, size: 40),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
                                Text('${c.relation} · ${c.phone}', style: const TextStyle(fontSize: 12.5)),
                              ]),
                            ),
                            IconButton(onPressed: () => Launch.call(context, c.phone), icon: const Icon(Icons.call_rounded, color: AppColors.primary)),
                            FilledButton.tonalIcon(
                              onPressed: _sharing ? null : () => _shareLocation(c),
                              icon: const Icon(Icons.share_location_rounded, size: 18),
                              label: const Text('Share'),
                              style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'CareNear does not replace emergency services. If someone is unconscious, not breathing or bleeding heavily, call 112 immediately.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.inkSoft),
            ),
          ],
        ),
      );
}

class _CallCard extends StatelessWidget {
  const _CallCard({required this.onCall});
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.emergency,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onCall,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                const _Pulse(child: Icon(Icons.call_rounded, color: AppColors.emergency, size: 28)),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Call ${AppConfig.emergencyNumber}', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                    Text('National emergency line · free', style: TextStyle(color: Colors.white70)),
                  ]),
                ),
                Icon(Icons.arrow_forward_rounded, color: Colors.white.withValues(alpha: .8)),
              ],
            ),
          ),
        ),
      );
}

class _Pulse extends StatefulWidget {
  const _Pulse({required this.child});
  final Widget child;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 60,
        height: 60,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, child) => Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 44 + 16 * _c.value,
                height: 44 + 16 * _c.value,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .35 * (1 - _c.value)), shape: BoxShape.circle),
              ),
              Container(width: 48, height: 48, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: child),
            ],
          ),
          child: widget.child,
        ),
      );
}

class _Guidance extends StatelessWidget {
  const _Guidance({required this.steps});
  final List<String> steps;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.emergency.withValues(alpha: .4), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.emergency),
              SizedBox(width: 8),
              Expanded(
                child: Text('Your symptoms need urgent in-person care',
                    style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.emergency, fontSize: 15)),
              ),
            ]),
            const SizedBox(height: 10),
            for (var i = 0; i < steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CircleAvatar(
                    radius: 11,
                    backgroundColor: AppColors.emergencySoft,
                    child: Text('${i + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.emergency)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(steps[i], style: const TextStyle(color: AppColors.ink, height: 1.35))),
                ]),
              ),
          ],
        ),
      );
}

class _NearestHero extends StatelessWidget {
  const _NearestHero({required this.item});
  final NearbyFacility item;

  @override
  Widget build(BuildContext context) {
    final f = item.facility;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AppImage(f.photos.firstOrNull, height: 130, width: double.infinity),
              const Positioned(left: 12, top: 12, child: Pill('NEAREST', filled: true, color: AppColors.emergency)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(f.name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(f.address),
                const SizedBox(height: 8),
                Wrap(spacing: 12, runSpacing: 4, children: [
                  TravelTime(item, mode: TravelMode.drive, large: true),
                  TravelTime(item, large: true),
                  Text(Fmt.distance(item.distanceMeters), style: const TextStyle(fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.emergency),
                      onPressed: () => Launch.call(context, f.phone),
                      icon: const Icon(Icons.call_rounded),
                      label: const Text('Call'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => Launch.directions(context, f.location, walking: false),
                      icon: const Icon(Icons.directions_rounded),
                      label: const Text('Directions'),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
