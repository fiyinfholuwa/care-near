import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../app/session_controller.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/geo.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/repositories.dart';
import '../../../di/app_dependencies.dart';
import 'widgets/facility_card.dart';
import 'widgets/location_sheet.dart';

/// GEO-S1 / PRD §8.1 Nearby: map and list with synced filters, category chips,
/// radius selector, auto-expand and manual location fallback.
class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key, this.initialCategory});
  final FacilityCategory? initialCategory;

  /// Lets other tabs focus Discover on a category even when it is already built.
  static final requestedCategory = ValueNotifier<FacilityCategory?>(null);

  static void open(BuildContext context, FacilityCategory category) {
    requestedCategory.value = category;
    context.go(Routes.nearby);
  }

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  late NearbyQuery _query;
  NearbyResult? _result;
  bool _loading = true;
  bool _showMap = true;
  String? _error;
  NearbyFacility? _selected;
  final _mapController = MapController();
  final _search = TextEditingController();
  Timer? _debounce;

  static const _medical = [
    FacilityCategory.pharmacy,
    FacilityCategory.hospital,
    FacilityCategory.clinic,
    FacilityCategory.lab,
    FacilityCategory.dentist,
    FacilityCategory.eye,
    FacilityCategory.maternity,
    FacilityCategory.mentalHealth,
    FacilityCategory.physio,
    FacilityCategory.emergency,
  ];
  static const _wellness = [FacilityCategory.gym, FacilityCategory.spa];

  @override
  void initState() {
    super.initState();
    final session = context.read<SessionController>();
    final initial = NearbyScreen.requestedCategory.value ?? widget.initialCategory;
    NearbyScreen.requestedCategory.value = null;
    _query = NearbyQuery(origin: session.location.point, categories: {?initial});
    NearbyScreen.requestedCategory.addListener(_onRequestedCategory);
    _init();
  }

  @override
  void dispose() {
    NearbyScreen.requestedCategory.removeListener(_onRequestedCategory);
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onRequestedCategory() {
    final c = NearbyScreen.requestedCategory.value;
    if (c == null) return;
    NearbyScreen.requestedCategory.value = null;
    _update(_query.copyWith(categories: {c}, wellness: c.isWellness));
  }

  Future<void> _init() async {
    final session = context.read<SessionController>();
    if (!session.hasLocation) await session.locate();
    if (!mounted) return;
    _update(_query.copyWith(origin: session.location.point));
  }

  Future<void> _update(NearbyQuery q) async {
    setState(() {
      _query = q;
      _loading = true;
      _error = null;
      _selected = null;
    });
    try {
      final r = await context.read<AppDependencies>().facilities.nearby(q);
      if (!mounted || q != _query) return;
      setState(() => _result = r);
      _fitMap(r);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted && q == _query) setState(() => _loading = false);
    }
  }

  void _fitMap(NearbyResult r) {
    if (!_showMap) return;
    final pts = [
      LatLng(_query.origin.lat, _query.origin.lng),
      ...r.items.map((n) => LatLng(n.facility.location.lat, n.facility.location.lng)),
    ];
    try {
      _mapController.fitCamera(CameraFit.coordinates(
        coordinates: pts,
        padding: const EdgeInsets.fromLTRB(40, 40, 40, 150),
        maxZoom: 16.5,
      ));
    } catch (_) {/* map not laid out yet */}
  }

  void _toggleCategory(FacilityCategory c) {
    _update(_query.copyWith(categories: _query.categories.contains(c) ? <FacilityCategory>{} : {c}));
  }

  Future<void> _changeLocation() async {
    final session = context.read<SessionController>();
    final picked = await showLocationSheet(context);
    if (picked == null || !mounted) return;
    if (picked.useGps) {
      final res = await session.locate();
      if (res != LocationPermissionResult.granted && mounted) {
        showSnack(context, 'Location is off. Type an address or drop a pin instead.');
      }
    } else {
      session.setManualLocation(picked.place!);
    }
    _update(_query.copyWith(origin: session.location.point));
  }

  void _dropPin(LatLng p) {
    context.read<SessionController>().setManualLocation(
          PlaceSuggestion('Dropped pin', '${p.latitude.toStringAsFixed(4)}, ${p.longitude.toStringAsFixed(4)}', LatLngPoint(p.latitude, p.longitude)),
        );
    showSnack(context, 'Searching around your pin');
    _update(_query.copyWith(origin: LatLngPoint(p.latitude, p.longitude)));
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final denied = session.permission == LocationPermissionResult.denied || session.permission == LocationPermissionResult.serviceOff;
    final cats = _query.wellness ? _wellness : _medical;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _TopBar(
              place: session.location.label,
              isManual: session.location.isManual,
              search: _search,
              showMap: _showMap,
              onLocation: _changeLocation,
              onToggleView: () {
                setState(() => _showMap = !_showMap);
                if (_showMap && _result != null) WidgetsBinding.instance.addPostFrameCallback((_) => _fitMap(_result!));
              },
              onSearch: (t) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 350), () => _update(_query.copyWith(text: t)));
              },
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _SegmentChip(
                    label: _query.wellness ? 'Wellness' : 'Medical',
                    icon: _query.wellness ? Icons.spa_rounded : Icons.medical_services_rounded,
                    onTap: () => _update(_query.copyWith(wellness: !_query.wellness, categories: {})),
                  ),
                  for (final c in cats)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        avatar: Icon(c.icon, size: 16, color: c.color),
                        label: Text(c.label),
                        selected: _query.categories.contains(c),
                        showCheckmark: false,
                        onSelected: (_) => _toggleCategory(c),
                      ),
                    ),
                ],
              ),
            ),
            _FiltersRow(query: _query, onChanged: _update),
            if (denied)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: InfoBanner(
                  icon: Icons.location_off_rounded,
                  color: AppColors.amber,
                  text: 'Location permission is off. Showing results for ${session.location.label}.',
                  action: TextButton(onPressed: _changeLocation, child: const Text('Change')),
                ),
              ),
            if (_result?.wasExpanded == true && !_loading)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: InfoBanner(
                  icon: Icons.zoom_out_map_rounded,
                  text: 'Fewer than 3 places within ${_result!.requestedRadiusMinutes} min, so we widened the search to ${_result!.radiusMinutes} min.',
                ),
              ),
            const SizedBox(height: 6),
            Expanded(
              child: _error != null
                  ? EmptyState(icon: Icons.wifi_off_rounded, title: 'Could not load nearby places', message: _error, action: FilledButton.tonal(onPressed: () => _update(_query), child: const Text('Retry')))
                  : _showMap
                      ? _MapView(
                          controller: _mapController,
                          query: _query,
                          result: _result,
                          loading: _loading,
                          selected: _selected,
                          onSelect: (n) => setState(() => _selected = n),
                          onLongPress: _dropPin,
                        )
                      : _ListView(result: _result, loading: _loading, mode: _query.mode),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.place,
    required this.isManual,
    required this.search,
    required this.showMap,
    required this.onLocation,
    required this.onToggleView,
    required this.onSearch,
  });

  final String place;
  final bool isManual;
  final TextEditingController search;
  final bool showMap;
  final VoidCallback onLocation;
  final VoidCallback onToggleView;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: onLocation,
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                      child: Row(children: [
                        Icon(isManual ? Icons.push_pin_rounded : Icons.my_location_rounded, color: AppColors.primary, size: 18),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(place,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink)),
                        ),
                        const Icon(Icons.keyboard_arrow_down_rounded),
                      ]),
                    ),
                  ),
                ),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, icon: Icon(Icons.map_rounded, size: 18)),
                    ButtonSegment(value: false, icon: Icon(Icons.view_list_rounded, size: 18)),
                  ],
                  selected: {showMap},
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    selectedBackgroundColor: AppColors.mint,
                  ),
                  onSelectionChanged: (_) => onToggleView(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: search,
              onChanged: onSearch,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search "paracetamol", "X-ray", "dentist"',
                prefixIcon: const Icon(Icons.search_rounded),
                isDense: true,
                suffixIcon: ValueListenableBuilder(
                  valueListenable: search,
                  builder: (_, v, _) => v.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            search.clear();
                            onSearch('');
                          },
                        ),
                ),
              ),
            ),
          ],
        ),
      );
}

class _SegmentChip extends StatelessWidget {
  const _SegmentChip({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ActionChip(
          backgroundColor: AppColors.ink,
          side: BorderSide.none,
          avatar: Icon(icon, size: 16, color: Colors.white),
          label: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            const Icon(Icons.swap_horiz_rounded, size: 16, color: Colors.white70),
          ]),
          onPressed: onTap,
        ),
      );
}

class _FiltersRow extends StatelessWidget {
  const _FiltersRow({required this.query, required this.onChanged});
  final NearbyQuery query;
  final ValueChanged<NearbyQuery> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 46,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          children: [
            // Travel mode toggle
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => onChanged(query.copyWith(mode: query.mode == TravelMode.walk ? TravelMode.drive : TravelMode.walk)),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(20)),
                child: Row(children: [
                  Icon(query.mode == TravelMode.walk ? Icons.directions_walk_rounded : Icons.directions_car_rounded,
                      size: 18, color: AppColors.primaryDark),
                ]),
              ),
            ),
            const SizedBox(width: 6),
            for (final r in AppConfig.radiusChipsMinutes)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text('$r min'),
                  selected: query.radiusMinutes == r,
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => onChanged(query.copyWith(radiusMinutes: r)),
                ),
              ),
            const SizedBox(width: 4),
            _Toggle(label: 'Open now', value: query.openNow, onTap: () => onChanged(query.copyWith(openNow: !query.openNow))),
            _Toggle(label: '24 hours', value: query.only24h, onTap: () => onChanged(query.copyWith(only24h: !query.only24h))),
            _Toggle(label: 'Verified', value: query.verifiedOnly, onTap: () => onChanged(query.copyWith(verifiedOnly: !query.verifiedOnly))),
          ],
        ),
      );
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.label, required this.value, required this.onTap});
  final String label;
  final bool value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 6),
        child: FilterChip(
          label: Text(label),
          selected: value,
          visualDensity: VisualDensity.compact,
          onSelected: (_) => onTap(),
        ),
      );
}

class _ListView extends StatelessWidget {
  const _ListView({required this.result, required this.loading, required this.mode});
  final NearbyResult? result;
  final bool loading;
  final TravelMode mode;

  @override
  Widget build(BuildContext context) {
    if (loading && result == null) return const SkeletonList(count: 5, height: 130);
    final items = result?.items ?? const [];
    if (items.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off_rounded,
        title: 'Nothing matches here',
        message: 'Try a wider radius, fewer filters or another category.',
      );
    }
    return Stack(
      children: [
        ListView.separated(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
          itemCount: items.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) => i == 0
              ? Text(
                  '${items.length} places within ${result!.radiusMinutes} min · ${result!.latencyMs} ms',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w600),
                )
              : FacilityCard(item: items[i - 1], mode: mode),
        ),
        if (loading) const LinearProgressIndicator(minHeight: 2),
      ],
    );
  }
}

class _MapView extends StatelessWidget {
  const _MapView({
    required this.controller,
    required this.query,
    required this.result,
    required this.loading,
    required this.selected,
    required this.onSelect,
    required this.onLongPress,
  });

  final MapController controller;
  final NearbyQuery query;
  final NearbyResult? result;
  final bool loading;
  final NearbyFacility? selected;
  final ValueChanged<NearbyFacility?> onSelect;
  final ValueChanged<LatLng> onLongPress;

  @override
  Widget build(BuildContext context) {
    final items = result?.items ?? const <NearbyFacility>[];
    final origin = LatLng(query.origin.lat, query.origin.lng);
    final showing = selected ?? (items.isNotEmpty ? items.first : null);
    return Stack(
      children: [
        FlutterMap(
          mapController: controller,
          options: MapOptions(
            initialCenter: origin,
            initialZoom: 15.5,
            onTap: (_, _) => onSelect(null),
            onLongPress: (_, p) => onLongPress(p),
          ),
          children: [
            TileLayer(urlTemplate: AppConfig.mapTileUrl, userAgentPackageName: AppConfig.mapUserAgent),
            CircleLayer(circles: [
              CircleMarker(
                point: origin,
                radius: (result?.radiusMinutes ?? query.radiusMinutes) * Geo.walkMetersPerMinute / Geo.routeDetourFactor,
                useRadiusInMeter: true,
                color: AppColors.primary.withValues(alpha: .07),
                borderColor: AppColors.primary.withValues(alpha: .35),
                borderStrokeWidth: 1.5,
              ),
            ]),
            MarkerLayer(markers: [
              Marker(point: origin, width: 26, height: 26, child: const _UserDot()),
              for (final n in items)
                Marker(
                  point: LatLng(n.facility.location.lat, n.facility.location.lng),
                  width: 46,
                  height: 52,
                  alignment: Alignment.topCenter,
                  child: GestureDetector(
                    onTap: () => onSelect(n),
                    child: _Pin(item: n, selected: identical(n, selected)),
                  ),
                ),
            ]),
          ],
        ),
        if (loading) const LinearProgressIndicator(minHeight: 2),
        Positioned(
          right: 12,
          top: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)]),
            child: Text('Long-press to drop a pin', style: TextStyle(fontSize: 11, color: AppColors.inkSoft.withValues(alpha: .9))),
          ),
        ),
        if (showing != null)
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: KeyedSubtree(key: ValueKey(showing.facility.id), child: FacilityCard(item: showing, mode: query.mode)),
            ),
          ),
        if (!loading && items.isEmpty)
          const Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: InfoBanner(text: 'No places match these filters. Try a wider radius.', icon: Icons.search_off_rounded),
          ),
      ],
    );
  }
}

class _UserDot extends StatelessWidget {
  const _UserDot();

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: AppColors.info,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: [BoxShadow(color: AppColors.info.withValues(alpha: .4), blurRadius: 12, spreadRadius: 4)],
        ),
      );
}

class _Pin extends StatelessWidget {
  const _Pin({required this.item, required this.selected});
  final NearbyFacility item;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = item.facility.category.color;
    final open = item.openState.isOpen;
    return AnimatedScale(
      scale: selected ? 1.2 : 1,
      duration: const Duration(milliseconds: 180),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: open ? c : AppColors.muted,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2))],
            ),
            child: Icon(item.facility.category.icon, color: Colors.white, size: 18),
          ),
          Container(width: 3, height: 10, color: open ? c : AppColors.muted),
        ],
      ),
    );
  }
}
