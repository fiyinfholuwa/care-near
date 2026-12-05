import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

/// Patient appointments tab: upcoming and past bookings (PRD §5.3).
class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  late Future<List<Appointment>> _future = _load();

  Future<List<Appointment>> _load() => context.read<AppDependencies>().appointments.list();

  void _reload() => setState(() => _future = _load());

  Future<void> _cancel(Appointment a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel appointment?'),
        content: Text(
          'Your consult with ${a.doctor.name} on ${Fmt.dateTime(a.start)} will be cancelled.\n\n'
          'Cancel more than 2 hours before the start time for a full refund to your wallet. '
          'Later cancellations receive a 50% credit.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep it')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.emergency, minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel appointment'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await context.read<AppDependencies>().appointments.cancel(a.id);
      if (!mounted) return;
      showSnack(context, 'Appointment cancelled. Refund goes to your wallet.');
      _reload();
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    }
  }

  Future<void> _reschedule(Appointment a) async {
    final slot = await showModalBottomSheet<TimeSlot>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _RescheduleSheet(doctor: a.doctor),
    );
    if (slot == null || !mounted) return;
    try {
      await context.read<AppDependencies>().appointments.reschedule(a.id, slot);
      if (!mounted) return;
      showSnack(context, 'Moved to ${Fmt.dateTime(slot.start)}');
      _reload();
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    }
  }

  void _join(Appointment a) {
    if (a.status == AppointmentStatus.ready) {
      showSnack(context, 'Connecting you to ${a.doctor.name}…');
    } else {
      showSnack(context, 'Your doctor will open the room at the appointment time.');
    }
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: const Text('Appointments'),
            bottom: const TabBar(tabs: [Tab(text: 'Upcoming'), Tab(text: 'Past')]),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => context.push(Routes.doctors),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Book a doctor'),
          ),
          body: FutureBuilder<List<Appointment>>(
            future: _future,
            builder: (context, snap) {
              if (snap.hasError) {
                return EmptyState(
                  icon: Icons.wifi_off_rounded,
                  title: 'Could not load appointments',
                  message: snap.error.toString(),
                  action: FilledButton.tonal(onPressed: _reload, child: const Text('Try again')),
                );
              }
              if (!snap.hasData) return const SkeletonList(count: 3, height: 150);
              final now = DateTime.now();
              final upcoming = snap.data!.where((a) => a.status.isUpcoming && a.start.isAfter(now.subtract(const Duration(hours: 1)))).toList();
              final past = snap.data!.where((a) => !upcoming.contains(a)).toList()..sort((a, b) => b.start.compareTo(a.start));
              return TabBarView(
                children: [
                  _List(
                    items: upcoming,
                    header: const InfoBanner(
                      icon: Icons.notifications_active_rounded,
                      color: AppColors.primary,
                      text: 'Reminders at 24h, 1h and 10 min before each appointment by push, SMS and WhatsApp.',
                    ),
                    empty: const EmptyState(
                      icon: Icons.event_available_rounded,
                      title: 'No upcoming appointments',
                      message: 'Book a verified doctor for a chat, audio or video consult.',
                    ),
                    onRefresh: () async => _reload(),
                    builder: (a) => _AppointmentCard(
                      appointment: a,
                      onJoin: () => _join(a),
                      onReschedule: () => _reschedule(a),
                      onCancel: () => _cancel(a),
                    ),
                  ),
                  _List(
                    items: past,
                    empty: const EmptyState(icon: Icons.history_rounded, title: 'No past appointments yet'),
                    onRefresh: () async => _reload(),
                    builder: (a) => _AppointmentCard(appointment: a),
                  ),
                ],
              );
            },
          ),
        ),
      );
}

class _List extends StatelessWidget {
  const _List({required this.items, required this.empty, required this.builder, required this.onRefresh, this.header});
  final List<Appointment> items;
  final Widget empty;
  final Widget Function(Appointment) builder;
  final Future<void> Function() onRefresh;
  final Widget? header;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
        onRefresh: onRefresh,
        child: items.isEmpty
            ? ListView(children: [if (header != null) Padding(padding: const EdgeInsets.all(16), child: header), empty])
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: items.length + (header == null ? 0 : 1),
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  if (header != null && i == 0) return header!;
                  return builder(items[i - (header == null ? 0 : 1)]);
                },
              ),
      );
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({required this.appointment, this.onJoin, this.onReschedule, this.onCancel});
  final Appointment appointment;
  final VoidCallback? onJoin;
  final VoidCallback? onReschedule;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final hasActions = onJoin != null;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(name: a.doctor.name, url: a.doctor.photoUrl, size: 50),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.doctor.name, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 15)),
                    Text(a.doctor.specialty, style: const TextStyle(fontSize: 12.5)),
                  ],
                ),
              ),
              Pill(a.status.label, color: a.status.color, dense: true),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(Fmt.dateTime(a.start),
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink, fontSize: 13)),
                ),
                Icon(a.channel.icon, size: 16, color: AppColors.primary),
                const SizedBox(width: 4),
                Text(a.channel.label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          if (a.reason != null || a.patientName != null) ...[
            const SizedBox(height: 10),
            if (a.patientName != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(children: [
                  const Icon(Icons.family_restroom_rounded, size: 15, color: AppColors.inkSoft),
                  const SizedBox(width: 6),
                  Text('For ${a.patientName}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                ]),
              ),
            if (a.reason != null) Text(a.reason!, style: const TextStyle(fontSize: 13)),
          ],
          if (hasActions) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(42)),
                    onPressed: onJoin,
                    icon: Icon(a.channel.icon, size: 18),
                    label: const Text('Join'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(42)),
                    onPressed: onReschedule,
                    child: const Text('Reschedule'),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Cancel appointment',
                  onPressed: onCancel,
                  icon: const Icon(Icons.close_rounded, color: AppColors.emergency),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 8),
            Text('Fee ${Fmt.money(a.fee)}', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ],
        ],
      ),
    );
  }
}

class _RescheduleSheet extends StatefulWidget {
  const _RescheduleSheet({required this.doctor});
  final Doctor doctor;

  @override
  State<_RescheduleSheet> createState() => _RescheduleSheetState();
}

class _RescheduleSheetState extends State<_RescheduleSheet> {
  late DateTime _day = DateTime.now();
  late Future<List<TimeSlot>> _slots = _load();

  Future<List<TimeSlot>> _load() => context.read<AppDependencies>().doctors.slots(widget.doctor.id, _day);

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pick a new time', style: Theme.of(context).textTheme.titleLarge),
          Text('with ${widget.doctor.name}'),
          const SizedBox(height: 14),
          SizedBox(
            height: 70,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 14,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final d = DateTime(today.year, today.month, today.day + i);
                final selected = d.day == _day.day && d.month == _day.month;
                return GestureDetector(
                  onTap: () => setState(() {
                    _day = d;
                    _slots = _load();
                  }),
                  child: Container(
                    width: 56,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: selected ? AppColors.primary : AppColors.border),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][d.weekday - 1],
                            style: TextStyle(fontSize: 12, color: selected ? Colors.white70 : AppColors.inkSoft)),
                        Text('${d.day}',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: selected ? Colors.white : AppColors.ink)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .35),
            child: FutureBuilder<List<TimeSlot>>(
              future: _slots,
              builder: (_, snap) {
                if (!snap.hasData) return const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
                final free = snap.data!.where((s) => s.isAvailable).toList();
                if (free.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text('No free slots this day. Try another date.'));
                return SingleChildScrollView(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in free)
                        ActionChip(label: Text(Fmt.time(s.start)), onPressed: () => Navigator.pop(context, s)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
