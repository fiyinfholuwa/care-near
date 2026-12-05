import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../../app/session_controller.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/geo.dart';
import '../../../../core/widgets/widgets.dart';
import '../onboarding_controller.dart';

/// Step 3: address and a precise entrance pin (PRD target: 95% of pins
/// within 30 m of the entrance). The pin stays centred; the user pans the map.
class LocationStep extends StatefulWidget {
  const LocationStep({super.key, required this.c});
  final OnboardingController c;

  @override
  State<LocationStep> createState() => _LocationStepState();
}

class _LocationStepState extends State<LocationStep> {
  final _map = MapController();
  bool _moving = false;
  bool _locating = false;

  OnboardingController get c => widget.c;

  Future<void> _useMyLocation() async {
    final session = context.read<SessionController>();
    setState(() => _locating = true);
    final res = await session.locate();
    if (!mounted) return;
    setState(() => _locating = false);
    if (res != LocationPermissionResult.granted) {
      showSnack(context, 'Location is off. Drag the map to your entrance instead.');
      return;
    }
    final p = session.location.point;
    _map.move(LatLng(p.lat, p.lng), 18);
    c.update((x) => x.copyWith(location: p));
  }

  @override
  Widget build(BuildContext context) {
    final a = c.app;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: Column(
            children: [
              TextFormField(
                initialValue: a.address,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Street address', prefixIcon: Icon(Icons.place_rounded), isDense: true),
                onChanged: (v) => c.update((x) => x.copyWith(address: v)),
              ),
              const SizedBox(height: 10),
              TextFormField(
                initialValue: a.landmark,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Landmark (optional)', hintText: 'e.g. Opposite Yaba bus stop', prefixIcon: Icon(Icons.flag_rounded), isDense: true),
                onChanged: (v) => c.update((x) => x.copyWith(landmark: v)),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _map,
                    options: MapOptions(
                      initialCenter: LatLng(a.location.lat, a.location.lng),
                      initialZoom: 17.5,
                      onPositionChanged: (camera, hasGesture) {
                        if (hasGesture && !_moving) setState(() => _moving = true);
                        c.update((x) => x.copyWith(location: LatLngPoint(camera.center.latitude, camera.center.longitude)));
                      },
                      onMapEvent: (e) {
                        if (e is MapEventMoveEnd || e is MapEventFlingAnimationEnd) {
                          if (_moving) setState(() => _moving = false);
                        }
                      },
                    ),
                    children: [
                      TileLayer(urlTemplate: AppConfig.mapTileUrl, userAgentPackageName: AppConfig.mapUserAgent),
                    ],
                  ),
                  // Fixed centre pin; lifts while the map moves.
                  IgnorePointer(
                    child: Center(
                      child: AnimatedSlide(
                        offset: Offset(0, _moving ? -0.75 : -0.5),
                        duration: const Duration(milliseconds: 150),
                        child: Icon(Icons.location_on_rounded, size: 52, color: a.category.color, shadows: const [Shadow(color: Colors.black38, blurRadius: 8)]),
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: Center(
                      child: Container(width: 8, height: 8, decoration: BoxDecoration(color: Colors.black.withValues(alpha: .35), shape: BoxShape.circle)),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    right: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
                      ),
                      child: const Row(children: [
                        Icon(Icons.pan_tool_alt_rounded, color: AppColors.primary, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text('Drag the map so the pin sits on your entrance — patients walk to this exact spot.',
                              style: TextStyle(fontSize: 12.5, color: AppColors.ink, height: 1.3)),
                        ),
                      ]),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: FloatingActionButton.extended(
                      heroTag: 'locate',
                      onPressed: _locating ? null : _useMyLocation,
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      icon: _locating
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.my_location_rounded),
                      label: const Text("I'm at the entrance"),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.ink.withValues(alpha: .8), borderRadius: BorderRadius.circular(10)),
                      child: Text('${a.location.lat.toStringAsFixed(5)}, ${a.location.lng.toStringAsFixed(5)}',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontFeatures: [FontFeature.tabularFigures()])),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
