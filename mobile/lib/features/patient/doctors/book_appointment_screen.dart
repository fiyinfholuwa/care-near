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
import '../consult/widgets/payment_method_picker.dart';

/// HN-003: view availability, pick a valid slot and channel, pay, confirm.
/// The slot is reserved during payment and released if payment fails.
class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key, required this.doctorId});
  final String doctorId;

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  Doctor? _doctor;
  DateTime _day = DateTime.now();
  Future<List<TimeSlot>>? _slots;
  TimeSlot? _slot;
  ConsultChannel _channel = ConsultChannel.video;
  PaymentMethod _method = PaymentMethod.wallet;
  String _forWhom = 'Me';
  List<FamilyMember> _family = [];
  final _reason = TextEditingController();
  bool _booking = false;

  @override
  void initState() {
    super.initState();
    final deps = context.read<AppDependencies>();
    deps.doctors.getById(widget.doctorId).then((d) {
      if (mounted) setState(() => _doctor = d);
    });
    deps.profile.family().then((f) {
      if (mounted) setState(() => _family = f);
    });
    _loadSlots();
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _loadSlots() => setState(() {
        _slot = null;
        _slots = context.read<AppDependencies>().doctors.slots(widget.doctorId, _day);
      });

  Future<void> _book() async {
    final doctor = _doctor!;
    setState(() => _booking = true);
    try {
      final reason = _reason.text.trim().isEmpty ? 'General consultation' : _reason.text.trim();
      final apt = await context.read<AppDependencies>().appointments.book(
            doctorId: doctor.id,
            slot: _slot!,
            channel: _channel,
            reason: _forWhom == 'Me' ? reason : '$_forWhom: $reason',
            method: _method,
          );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (c) => AlertDialog(
          icon: const Icon(Icons.event_available_rounded, color: AppColors.success, size: 52),
          title: const Text('Appointment confirmed'),
          content: Text(
            '${_channel.label} with ${doctor.name}\n${Fmt.dateTime(apt.start)}\n\n'
            "We'll remind you 24 hours, 1 hour and 10 minutes before.",
            textAlign: TextAlign.center,
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(c);
                context.go(Routes.appointments);
              },
              child: const Text('View appointments'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      showSnack(context, e.toString(), error: true);
      _loadSlots(); // refresh so a taken slot disappears
    } finally {
      if (mounted) setState(() => _booking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final doctor = _doctor;
    return Scaffold(
      appBar: AppBar(title: const Text('Book appointment')),
      body: doctor == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                AppCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(children: [
                    Avatar(name: doctor.name, url: doctor.photoUrl, size: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(doctor.name, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                        Text(doctor.specialty),
                      ]),
                    ),
                    Text(Fmt.money(doctor.fee), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary)),
                  ]),
                ),
                const SizedBox(height: 20),
                const SectionHeader('Choose a day'),
                _DayStrip(selected: _day, onSelect: (d) {
                  _day = d;
                  _loadSlots();
                }),
                const SizedBox(height: 16),
                const SectionHeader('Available times'),
                FutureBuilder<List<TimeSlot>>(
                  future: _slots,
                  builder: (context, snap) {
                    if (!snap.hasData) return const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator()));
                    final slots = snap.data!;
                    if (!slots.any((s) => s.isAvailable)) {
                      return const InfoBanner(text: 'No free slots on this day. Try another day.', icon: Icons.event_busy_rounded);
                    }
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final s in slots)
                          ChoiceChip(
                            label: Text(Fmt.time(s.start)),
                            selected: _slot?.id == s.id,
                            showCheckmark: false,
                            onSelected: s.isAvailable ? (_) => setState(() => _slot = s) : null,
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                const SectionHeader('How do you want to talk?'),
                SegmentedButton<ConsultChannel>(
                  segments: [for (final c in doctor.channels) ButtonSegment(value: c, icon: Icon(c.icon), label: Text(c.label.split(' ').first))],
                  selected: {_channel},
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(selectedBackgroundColor: AppColors.mint),
                  onSelectionChanged: (s) => setState(() => _channel = s.first),
                ),
                const SizedBox(height: 20),
                const SectionHeader('Who is this for?'),
                Wrap(spacing: 8, children: [
                  for (final who in ['Me', ..._family.map((f) => f.name)])
                    ChoiceChip(label: Text(who), selected: _forWhom == who, onSelected: (_) => setState(() => _forWhom = who)),
                ]),
                const SizedBox(height: 16),
                TextField(
                  controller: _reason,
                  maxLines: 2,
                  decoration: const InputDecoration(hintText: 'Reason for the visit (optional)'),
                ),
                const SizedBox(height: 20),
                const SectionHeader('Pay with'),
                PaymentMethodPicker(value: _method, onChanged: (m) => setState(() => _method = m)),
              ],
            ),
      bottomNavigationBar: doctor == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: LoadingButton(
                  label: _slot == null ? 'Select a time' : 'Pay ${Fmt.money(doctor.fee)} & confirm',
                  loading: _booking,
                  onPressed: _slot == null ? null : _book,
                ),
              ),
            ),
    );
  }
}

class _DayStrip extends StatelessWidget {
  const _DayStrip({required this.selected, required this.onSelect});
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 14,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final d = today.add(Duration(days: i));
          final sel = d.day == selected.day && d.month == selected.month;
          return GestureDetector(
            onTap: () => onSelect(d),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 60,
              decoration: BoxDecoration(
                color: sel ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: sel ? AppColors.primary : AppColors.border),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(i == 0 ? 'Today' : DateFormat('EEE').format(d),
                    style: TextStyle(fontSize: 12, color: sel ? Colors.white70 : AppColors.inkSoft)),
                const SizedBox(height: 2),
                Text('${d.day}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: sel ? Colors.white : AppColors.ink)),
              ]),
            ),
          );
        },
      ),
    );
  }
}
