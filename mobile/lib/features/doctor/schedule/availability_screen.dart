import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

/// DR-2: recurring weekly availability, slot length and buffers.
class AvailabilityScreen extends StatefulWidget {
  const AvailabilityScreen({super.key});

  @override
  State<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _DayRule {
  _DayRule(this.weekday, {this.enabled = false, this.start = 9 * 60, this.end = 17 * 60});
  final int weekday;
  bool enabled;
  int start;
  int end;
}

class _AvailabilityScreenState extends State<AvailabilityScreen> {
  static const _names = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  List<_DayRule>? _days;
  int _slot = 20;
  bool _buffer = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final deps = context.read<AppDependencies>();
    final results = await Future.wait([deps.practice.availability(), deps.practice.profile()]);
    final blocks = results[0] as List<AvailabilityBlock>;
    final profile = results[1] as DoctorPracticeProfile;
    if (!mounted) return;
    setState(() {
      _slot = profile.slotMinutes;
      _days = [
        for (var d = 1; d <= 7; d++)
          () {
            final b = blocks.where((b) => b.weekday == d).firstOrNull;
            return b == null ? _DayRule(d) : _DayRule(d, enabled: true, start: b.startMinute, end: b.endMinute);
          }(),
      ];
    });
  }

  Future<void> _pickTime(_DayRule rule, {required bool start}) async {
    final m = start ? rule.start : rule.end;
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60));
    if (picked == null) return;
    final value = picked.hour * 60 + picked.minute;
    setState(() {
      if (start) {
        rule.start = value;
        if (rule.end <= value) rule.end = value + 60;
      } else {
        if (value > rule.start) rule.end = value;
      }
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final blocks = [
        for (final d in _days!.where((d) => d.enabled)) AvailabilityBlock(weekday: d.weekday, startMinute: d.start, endMinute: d.end),
      ];
      await context.read<AppDependencies>().practice.saveAvailability(blocks, _slot);
      if (!mounted) return;
      showSnack(context, 'Availability saved');
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  int get _weeklySlots {
    final step = _slot + (_buffer ? 5 : 0);
    return _days?.where((d) => d.enabled).fold<int>(0, (s, d) => s + (d.end - d.start) ~/ step) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final days = _days;
    return Scaffold(
      appBar: AppBar(title: const Text('Availability')),
      body: days == null
          ? const SkeletonList(count: 6, height: 64)
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                InfoBanner(
                  icon: Icons.event_repeat_rounded,
                  text: 'These hours repeat every week. That gives patients about $_weeklySlots bookable slots.',
                ),
                const SizedBox(height: 16),
                const SectionHeader('Weekly hours'),
                for (final d in days)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 96,
                            child: Text(_names[d.weekday - 1],
                                style: TextStyle(fontWeight: FontWeight.w700, color: d.enabled ? AppColors.ink : AppColors.muted)),
                          ),
                          Expanded(
                            child: d.enabled
                                ? Row(
                                    children: [
                                      _TimeChip(label: Fmt.clock(d.start), onTap: () => _pickTime(d, start: true)),
                                      const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Text('–')),
                                      _TimeChip(label: Fmt.clock(d.end), onTap: () => _pickTime(d, start: false)),
                                    ],
                                  )
                                : const Text('Unavailable', style: TextStyle(color: AppColors.muted)),
                          ),
                          Switch(value: d.enabled, onChanged: (v) => setState(() => d.enabled = v)),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                const SectionHeader('Slot length'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final m in const [15, 20, 30])
                      ChoiceChip(label: Text('$m min'), selected: _slot == m, onSelected: (_) => setState(() => _slot = m)),
                  ],
                ),
                const SizedBox(height: 16),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: SwitchListTile(
                    value: _buffer,
                    onChanged: (v) => setState(() => _buffer = v),
                    title: const Text('5-minute buffer between consults', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Time to finish notes before the next patient'),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: LoadingButton(label: 'Save availability', loading: _saving, onPressed: days == null ? null : _save),
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  const _TimeChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(10)),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryDark, fontSize: 13)),
        ),
      );
}
