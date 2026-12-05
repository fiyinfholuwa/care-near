import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/models.dart';

const _dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

/// Suggested services per category; representatives can add their own.
List<String> suggestedServices(FacilityCategory c) => switch (c) {
      FacilityCategory.pharmacy => ['Prescription filling', 'Blood pressure check', 'Malaria test', 'Vaccination', 'Diabetes supplies', 'Health store', 'Baby care'],
      FacilityCategory.hospital ||
      FacilityCategory.clinic ||
      FacilityCategory.emergency =>
        ['GP consultation', 'Emergency', 'Antenatal', 'X-ray', 'Lab tests', 'Surgery', 'Paediatrics', 'Pharmacy', 'Vaccination'],
      FacilityCategory.lab => ['Full blood count', 'Malaria test', 'X-ray', 'Ultrasound', 'COVID test', 'Lipid profile', 'Home sample collection'],
      FacilityCategory.dentist => ['Check-up', 'Cleaning', 'Fillings', 'Extraction', 'Braces', 'Whitening'],
      FacilityCategory.eye => ['Eye test', 'Glasses', 'Contact lenses', 'Glaucoma screening', 'Cataract assessment'],
      FacilityCategory.maternity => ['Antenatal', 'Delivery', 'Immunisation', 'Paediatric clinic', 'Family planning'],
      FacilityCategory.physio => ['Sports injury', 'Back pain', 'Rehabilitation', 'Massage therapy'],
      FacilityCategory.mentalHealth => ['Counselling', 'Psychiatry', 'Support groups', 'Addiction support'],
      FacilityCategory.gym => ['Gym', 'Classes', 'Personal training', 'Nutrition advice'],
      FacilityCategory.spa => ['Massage', 'Sauna', 'Wellness'],
    };

const paymentOptions = ['Cash', 'Card', 'Transfer', 'USSD', 'HMO'];

/// Chip selector for services, with "Add custom".
class ServicesEditor extends StatelessWidget {
  const ServicesEditor({super.key, required this.category, required this.selected, required this.onChanged});
  final FacilityCategory category;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  Future<void> _addCustom(BuildContext context) async {
    final ctrl = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Add a service'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'e.g. Free BP check on Saturdays'),
          onSubmitted: (v) => Navigator.pop(c, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, ctrl.text), child: const Text('Add')),
        ],
      ),
    );
    final v = value?.trim();
    if (v != null && v.isNotEmpty && !selected.contains(v)) onChanged([...selected, v]);
  }

  @override
  Widget build(BuildContext context) {
    final options = {...suggestedServices(category), ...selected}.toList();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final s in options)
          FilterChip(
            label: Text(s),
            selected: selected.contains(s),
            onSelected: (v) => onChanged(v ? [...selected, s] : selected.where((x) => x != s).toList()),
          ),
        ActionChip(
          avatar: const Icon(Icons.add_rounded, size: 18, color: AppColors.primary),
          label: const Text('Add custom'),
          onPressed: () => _addCustom(context),
        ),
      ],
    );
  }
}

/// 24-hour switch plus per-weekday opening hours (structured, PRD GEO-6).
class HoursEditor extends StatelessWidget {
  const HoursEditor({super.key, required this.hours, required this.is24h, required this.onChanged});
  final List<DayHours> hours;
  final bool is24h;
  final void Function(List<DayHours> hours, bool is24h) onChanged;

  DayHours? _day(int d) => hours.where((h) => h.weekday == d).firstOrNull;

  void _set(int weekday, DayHours? value) {
    final next = hours.where((h) => h.weekday != weekday).toList();
    if (value != null) next.add(value);
    next.sort((a, b) => a.weekday.compareTo(b.weekday));
    onChanged(next, is24h);
  }

  Future<void> _pick(BuildContext context, DayHours h, {required bool open}) async {
    final minute = open ? h.openMinute : h.closeMinute % 1440;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60));
    if (t == null) return;
    final m = t.hour * 60 + t.minute;
    if (open) {
      var close = h.closeMinute % 1440;
      if (close <= m) close += 1440;
      _set(h.weekday, DayHours(h.weekday, m, close));
    } else {
      // A closing time earlier than opening means "past midnight".
      _set(h.weekday, DayHours(h.weekday, h.openMinute, m <= h.openMinute ? m + 1440 : m));
    }
  }

  void _copyMonday() {
    final mon = _day(1);
    if (mon == null) return;
    onChanged([for (var d = 1; d <= 7; d++) DayHours(d, mon.openMinute, mon.closeMinute)], is24h);
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: SwitchListTile(
              value: is24h,
              onChanged: (v) => onChanged(hours, v),
              title: const Text('Open 24 hours, every day', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
              subtitle: const Text('Shown to patients as "Open 24 hours"'),
              secondary: const Icon(Icons.nightlight_round, color: AppColors.primary),
            ),
          ),
          if (!is24h) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _day(1) == null ? null : _copyMonday,
                icon: const Icon(Icons.copy_all_rounded, size: 18),
                label: const Text('Copy Monday to all days'),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
              child: Column(
                children: [
                  for (var d = 1; d <= 7; d++) ...[
                    _DayRow(
                      name: _dayNames[d - 1],
                      hours: _day(d),
                      onToggle: (open) => _set(d, open ? DayHours(d, 8 * 60, 20 * 60) : null),
                      onPickOpen: () => _pick(context, _day(d)!, open: true),
                      onPickClose: () => _pick(context, _day(d)!, open: false),
                    ),
                    if (d < 7) const Divider(height: 1),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.name, required this.hours, required this.onToggle, required this.onPickOpen, required this.onPickClose});
  final String name;
  final DayHours? hours;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickOpen;
  final VoidCallback onPickClose;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(
              width: 92,
              child: Text(name, style: TextStyle(fontWeight: FontWeight.w700, color: hours == null ? AppColors.muted : AppColors.ink)),
            ),
            Expanded(
              child: hours == null
                  ? const Text('Closed', style: TextStyle(color: AppColors.muted))
                  : Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 4,
                      children: [
                        _TimeChip(label: Fmt.clock(hours!.openMinute), onTap: onPickOpen),
                        const Text('–'),
                        _TimeChip(label: Fmt.clock(hours!.closeMinute) + (hours!.closeMinute > 1440 ? ' +1' : ''), onTap: onPickClose),
                      ],
                    ),
            ),
            Switch(value: hours != null, onChanged: onToggle),
          ],
        ),
      );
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(color: AppColors.mint.withValues(alpha: .6), borderRadius: BorderRadius.circular(10)),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryDark)),
        ),
      );
}

/// Simple bar chart built from plain widgets (no chart dependency).
class MiniBarChart extends StatelessWidget {
  const MiniBarChart({super.key, required this.values, this.height = 120, this.labelEvery = 7});
  final List<int> values;
  final double height;
  final int labelEvery;

  @override
  Widget build(BuildContext context) {
    final max = values.isEmpty ? 1 : values.reduce((a, b) => a > b ? a : b).clamp(1, 1 << 30);
    return SizedBox(
      height: height + 18,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: values[i] / max),
                    duration: Duration(milliseconds: 500 + i * 30),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, _) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2.5),
                      height: (height * v).clamp(3, height),
                      decoration: BoxDecoration(
                        color: i == values.length - 1 ? AppColors.primary : AppColors.accent.withValues(alpha: .45),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    i == values.length - 1 ? 'Today' : ((values.length - 1 - i) % labelEvery == 0 ? '-${values.length - 1 - i}d' : ''),
                    style: const TextStyle(fontSize: 10, color: AppColors.muted),
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                    softWrap: false,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
