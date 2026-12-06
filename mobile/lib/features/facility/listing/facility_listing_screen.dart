import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/geo.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import '../../patient/nearby/widgets/facility_card.dart';
import '../widgets/facility_editors.dart';

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// GEO-10: the representative edits the live listing; every change goes to
/// the data team for approval before patients see it.
class FacilityListingScreen extends StatefulWidget {
  const FacilityListingScreen({super.key});

  @override
  State<FacilityListingScreen> createState() => _FacilityListingScreenState();
}

class _FacilityListingScreenState extends State<FacilityListingScreen> {
  late Future<FacilityWorkspace> _future = _load();

  Future<FacilityWorkspace> _load() => context.read<AppDependencies>().facilityOwner.workspace();

  Future<void> _reload() async {
    final f = _load();
    setState(() => _future = f);
    await f;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('My listing'), automaticallyImplyLeading: false),
        body: FutureBuilder<FacilityWorkspace>(
          future: _future,
          builder: (context, snap) {
            if (snap.hasError) {
              return EmptyState(
                icon: Icons.wifi_off_rounded,
                title: 'Could not load your listing',
                message: snap.error.toString(),
                action: FilledButton.tonal(onPressed: _reload, child: const Text('Try again')),
              );
            }
            if (!snap.hasData) return const SkeletonList(count: 4, height: 110);
            final ws = snap.data!;
            if (!ws.isLive) {
              return EmptyState(
                icon: Icons.storefront_rounded,
                title: 'Your listing is not live yet',
                message: 'Finish onboarding and we will publish it once your documents are verified.',
                action: FilledButton(
                  onPressed: () async {
                    await context.push(Routes.facOnboarding);
                    await _reload();
                  },
                  child: Text(ws.application == null ? 'Start onboarding' : 'Open application'),
                ),
              );
            }
            return _Editor(key: ValueKey(ws.facility!.id), workspace: ws, onSubmitted: _reload);
          },
        ),
      );
}

class _Editor extends StatefulWidget {
  const _Editor({super.key, required this.workspace, required this.onSubmitted});
  final FacilityWorkspace workspace;
  final Future<void> Function() onSubmitted;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final Facility _f = widget.workspace.facility!;
  late List<DayHours> _hours = _f.hours;
  late bool _is24h = _f.is24h;
  late List<String> _services = _f.services;
  late String _phone = _f.phone;
  final Map<String, String> _changes = {};
  bool _sending = false;

  void _mark(String key, String summary) => setState(() => _changes[key] = summary);

  String _hoursText(List<DayHours> h, bool is24) =>
      is24 ? 'Open 24 hours' : h.map((d) => '${_days[d.weekday - 1]} ${Fmt.clock(d.openMinute)}–${Fmt.clock(d.closeMinute)}').join(', ');

  Future<void> _editHours() async {
    var hours = _hours;
    var is24 = _is24h;
    final ok = await _sheet(
      title: 'Opening hours',
      builder: (setSheet) => HoursEditor(
        hours: hours,
        is24h: is24,
        onChanged: (h, v) => setSheet(() {
          hours = h;
          is24 = v;
        }),
      ),
    );
    if (ok != true) return;
    _hours = hours;
    _is24h = is24;
    _mark('hours', 'Hours: ${_hoursText(hours, is24)}');
  }

  Future<void> _editServices() async {
    var services = _services;
    final ok = await _sheet(
      title: 'Services',
      builder: (setSheet) => ServicesEditor(category: _f.category, selected: services, onChanged: (s) => setSheet(() => services = s)),
    );
    if (ok != true) return;
    _services = services;
    _mark('services', 'Services: ${services.join(', ')}');
  }

  Future<void> _editPhone() async {
    final ctrl = TextEditingController(text: _phone);
    final value = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Phone number'),
        content: TextField(controller: ctrl, keyboardType: TextInputType.phone, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, ctrl.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (value == null || value.isEmpty || value == _phone) return;
    _phone = value;
    _mark('phone', 'Phone: $value');
  }

  Future<bool?> _sheet({required String title, required Widget Function(StateSetter setSheet) builder}) => showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (c) => StatefulBuilder(
          builder: (c, setSheet) => SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * .85),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Row(children: [
                    Expanded(child: Text(title, style: Theme.of(c).textTheme.titleLarge)),
                    FilledButton(onPressed: () => Navigator.pop(c, true), style: FilledButton.styleFrom(minimumSize: const Size(90, 42)), child: const Text('Done')),
                  ]),
                ),
                Flexible(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 20), child: builder(setSheet))),
              ]),
            ),
          ),
        ),
      );

  Future<void> _submit() async {
    final base = widget.workspace.application;
    if (base == null) return;
    setState(() => _sending = true);
    try {
      await context.read<AppDependencies>().facilityOwner.requestListingChange(
            base.copyWith(hours: _hours, is24h: _is24h, services: _services, phone: _phone),
            _changes.values.join(' · '),
          );
      if (!mounted) return;
      showSnack(context, 'Sent for approval. We will notify you when it is live.');
      setState(_changes.clear);
      await widget.onSubmitted();
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = NearbyFacility(
      facility: _f,
      distanceMeters: 250,
      walkMinutes: Geo.walkMinutes(250),
      driveMinutes: Geo.driveMinutes(250),
      openState: _f.openStateAt(DateTime.now()),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        const SectionHeader('How patients see you'),
        FacilityCard(item: preview, onTap: () {}),
        const SizedBox(height: 14),
        const InfoBanner(
          icon: Icons.fact_check_rounded,
          color: AppColors.primary,
          text: 'Edits are checked by our data team before going live, usually the same day.',
        ),
        const SizedBox(height: 18),
        _EditRow(
          icon: Icons.schedule_rounded,
          title: 'Opening hours',
          value: _hoursText(_hours, _is24h),
          changed: _changes.containsKey('hours'),
          onTap: _editHours,
        ),
        _EditRow(
          icon: Icons.medical_services_rounded,
          title: 'Services',
          value: _services.join(', '),
          changed: _changes.containsKey('services'),
          onTap: _editServices,
        ),
        _EditRow(icon: Icons.call_rounded, title: 'Phone', value: _phone, changed: _changes.containsKey('phone'), onTap: _editPhone),
        _EditRow(
          icon: Icons.place_rounded,
          title: 'Address & pin',
          value: _f.address,
          onTap: () => showSnack(context, 'To move your pin, contact support – we re-check the location on site.'),
        ),
        const SizedBox(height: 18),
        const SectionHeader('Photos'),
        GridView.count(
          padding: EdgeInsets.zero,
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: [
            for (final p in _f.photos) AppImage(p, radius: 14, fallbackIcon: _f.category.icon),
            Material(
              color: AppColors.mint.withValues(alpha: .6),
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => showSnack(context, 'Photo added (demo). It will show after review.'),
                child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.add_a_photo_rounded, color: AppColors.primary),
                  SizedBox(height: 4),
                  Text('Add photo', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryDark, fontSize: 12.5)),
                ]),
              ),
            ),
          ],
        ),
        if (_changes.isNotEmpty) ...[
          const SizedBox(height: 20),
          LoadingButton(
            label: 'Submit ${_changes.length} change${_changes.length == 1 ? '' : 's'} for approval',
            icon: Icons.send_rounded,
            loading: _sending,
            onPressed: _submit,
          ),
        ],
        if (widget.workspace.changeRequests.isNotEmpty) ...[
          const SizedBox(height: 22),
          const SectionHeader('Change requests'),
          for (final c in widget.workspace.changeRequests)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(c.summary, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
                      Text('Sent ${Fmt.relative(c.submittedAt)}', style: const TextStyle(fontSize: 12)),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  Pill(c.status.label, color: c.status.color, dense: true),
                ]),
              ),
            ),
        ],
      ],
    );
  }
}

class _EditRow extends StatelessWidget {
  const _EditRow({required this.icon, required this.title, required this.value, required this.onTap, this.changed = false});
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;
  final bool changed;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: AppCard(
          onTap: onTap,
          padding: const EdgeInsets.all(14),
          color: changed ? AppColors.amberSoft.withValues(alpha: .6) : null,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                  if (changed) ...[const SizedBox(width: 8), const Pill('Edited', color: AppColors.amber, dense: true)],
                ]),
                const SizedBox(height: 3),
                Text(value.isEmpty ? 'Not set' : value, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, height: 1.35)),
              ]),
            ),
            const Icon(Icons.edit_rounded, size: 18, color: AppColors.muted),
          ]),
        ),
      );
}
