import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

class DoctorScheduleScreen extends StatefulWidget {
  const DoctorScheduleScreen({super.key});

  @override
  State<DoctorScheduleScreen> createState() => _DoctorScheduleScreenState();
}

class _DoctorScheduleScreenState extends State<DoctorScheduleScreen> {
  late final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _day = _today;

  @override
  Widget build(BuildContext context) {
    final practice = context.read<AppDependencies>().practice;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push(Routes.drAvailability),
            icon: const Icon(Icons.tune_rounded, size: 18),
            label: const Text('Availability'),
          ),
        ],
      ),
      body: Column(
        children: [
          _DateStrip(
            start: _today,
            selected: _day,
            onSelect: (d) => setState(() => _day = d),
          ),
          const Divider(),
          Expanded(
            child: AsyncView<List<Appointment>>(
              key: ValueKey(_day),
              load: () => practice.schedule(_day),
              loading: const SkeletonList(count: 4, height: 78),
              builder: (_, items, reload) {
                if (items.isEmpty) {
                  return EmptyState(
                    icon: Icons.event_available_rounded,
                    title: _day.weekday == DateTime.sunday ? 'Day off' : 'No consults booked',
                    message: 'Patients can book any open slot from your availability.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => reload(),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    itemCount: items.length,
                    itemBuilder: (_, i) => _TimelineRow(appointment: items[i], isLast: i == items.length - 1),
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

class _DateStrip extends StatelessWidget {
  const _DateStrip({required this.start, required this.selected, required this.onSelect});
  final DateTime start;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 86,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: 14,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final d = start.add(Duration(days: i));
            final active = DateUtils.isSameDay(d, selected);
            return GestureDetector(
              onTap: () => onSelect(d),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 56,
                decoration: BoxDecoration(
                  color: active ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: active ? AppColors.primary : AppColors.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(i == 0 ? 'Today' : DateFormat('EEE').format(d),
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: active ? Colors.white70 : AppColors.muted)),
                    const SizedBox(height: 4),
                    Text('${d.day}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: active ? Colors.white : AppColors.ink)),
                  ],
                ),
              ),
            );
          },
        ),
      );
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.appointment, required this.isLast});
  final Appointment appointment;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 64,
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(Fmt.time(a.start), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AppColors.ink)),
            ),
          ),
          Column(
            children: [
              const SizedBox(height: 16),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: a.status.color, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
              ),
              if (!isLast) Expanded(child: Container(width: 2, color: AppColors.border)),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.patientName ?? 'Patient', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
                          const SizedBox(height: 2),
                          Text(a.reason ?? '', style: const TextStyle(fontSize: 12.5)),
                          const SizedBox(height: 8),
                          Row(children: [
                            Icon(a.channel.icon, size: 16, color: AppColors.primary),
                            const SizedBox(width: 4),
                            Text(a.channel.label, style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600)),
                          ]),
                        ],
                      ),
                    ),
                    Pill(a.status.label, color: a.status.color, dense: true),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
