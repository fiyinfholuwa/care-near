import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/repositories/repositories.dart';
import '../../../../di/app_dependencies.dart';

class LocationChoice {
  const LocationChoice.gps() : useGps = true, place = null;
  const LocationChoice.place(this.place) : useGps = false;
  final bool useGps;
  final PlaceSuggestion? place;
}

/// GEO-1: use GPS, or type an address when permission is denied.
Future<LocationChoice?> showLocationSheet(BuildContext context) => showModalBottomSheet<LocationChoice>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _LocationSheet(),
    );

class _LocationSheet extends StatefulWidget {
  const _LocationSheet();

  @override
  State<_LocationSheet> createState() => _LocationSheetState();
}

class _LocationSheetState extends State<_LocationSheet> {
  List<PlaceSuggestion> _results = [];
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _search(String t) async {
    final r = await context.read<AppDependencies>().facilities.searchPlaces(t);
    if (mounted) setState(() => _results = r);
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Where are you?', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 14),
            TextField(
              autofocus: false,
              decoration: const InputDecoration(hintText: 'Type an area, street or landmark', prefixIcon: Icon(Icons.search_rounded)),
              onChanged: (t) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 250), () => _search(t));
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(backgroundColor: AppColors.mint, child: Icon(Icons.my_location_rounded, color: AppColors.primary)),
              title: const Text('Use my current location', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('We only use it to find care near you'),
              onTap: () => Navigator.pop(context, const LocationChoice.gps()),
            ),
            const Divider(),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .4),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final p in _results)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.place_outlined, color: AppColors.inkSoft),
                      title: Text(p.title),
                      subtitle: Text(p.subtitle),
                      onTap: () => Navigator.pop(context, LocationChoice.place(p)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            const Text('Tip: on the map, long-press anywhere to drop a pin.', style: TextStyle(fontSize: 12, color: AppColors.muted)),
          ],
        ),
      );
}
