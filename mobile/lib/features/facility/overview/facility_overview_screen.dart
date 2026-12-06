import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import 'live_view.dart';
import 'status_view.dart';
import 'welcome_view.dart';

/// Facility home: welcome (not started) → application status → live dashboard.
class FacilityOverviewScreen extends StatefulWidget {
  const FacilityOverviewScreen({super.key});

  @override
  State<FacilityOverviewScreen> createState() => _FacilityOverviewScreenState();
}

class _FacilityOverviewScreenState extends State<FacilityOverviewScreen> {
  late Future<FacilityWorkspace> _future = _load();

  Future<FacilityWorkspace> _load() => context.read<AppDependencies>().facilityOwner.workspace();

  Future<void> _reload() async {
    final f = _load();
    setState(() => _future = f);
    await f;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: FutureBuilder<FacilityWorkspace>(
          future: _future,
          builder: (context, snap) {
            if (snap.hasError) {
              return EmptyState(
                icon: Icons.wifi_off_rounded,
                title: 'Could not load your facility',
                message: snap.error.toString(),
                action: FilledButton.tonal(onPressed: _reload, child: const Text('Try again')),
              );
            }
            if (!snap.hasData) return const SafeArea(child: SkeletonList(count: 4, height: 120));
            final ws = snap.data!;
            final Widget child;
            if (ws.isLive) {
              child = LiveView(workspace: ws, onChanged: _reload);
            } else if (ws.application == null) {
              child = WelcomeView(onChanged: _reload);
            } else {
              child = StatusView(application: ws.application!, onChanged: _reload);
            }
            return RefreshIndicator(onRefresh: _reload, child: child);
          },
        ),
      );
}
