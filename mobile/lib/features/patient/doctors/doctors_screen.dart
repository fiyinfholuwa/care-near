import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import 'widgets/doctor_card.dart';

/// TM-1 / PRD §8.1 Find a doctor: specialty, price, gender, language,
/// availability and rating filters.
class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key, this.initialSpecialty});
  final String? initialSpecialty;

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  late DoctorFilter _filter = DoctorFilter(specialty: widget.initialSpecialty);
  late Future<List<Doctor>> _future;
  List<String> _specialties = [];
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    final repo = context.read<AppDependencies>().doctors;
    _future = repo.list(_filter);
    repo.specialties().then((s) {
      if (mounted) setState(() => _specialties = s);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _apply(DoctorFilter f) => setState(() {
        _filter = f;
        _future = context.read<AppDependencies>().doctors.list(f);
      });

  DoctorFilter _copy({
    String? specialty,
    bool clearSpecialty = false,
    String? query,
    String? gender,
    bool clearGender = false,
    String? language,
    bool clearLanguage = false,
    bool? onlineOnly,
    int? maxFee,
    bool clearFee = false,
    DoctorSort? sort,
  }) =>
      DoctorFilter(
        specialty: clearSpecialty ? null : specialty ?? _filter.specialty,
        query: query ?? _filter.query,
        gender: clearGender ? null : gender ?? _filter.gender,
        language: clearLanguage ? null : language ?? _filter.language,
        onlineOnly: onlineOnly ?? _filter.onlineOnly,
        maxFee: clearFee ? null : maxFee ?? _filter.maxFee,
        sort: sort ?? _filter.sort,
      );

  Future<void> _openFilters() async {
    final result = await showModalBottomSheet<DoctorFilter>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _FilterSheet(filter: _filter, copy: _copy),
    );
    if (result != null) _apply(result);
  }

  int get _activeFilters =>
      [_filter.gender, _filter.language, _filter.maxFee].where((v) => v != null).length + (_filter.sort != DoctorSort.recommended ? 1 : 0);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Find a doctor')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(hintText: 'Name or specialty', prefixIcon: Icon(Icons.search_rounded), isDense: true),
                      onChanged: (t) {
                        _debounce?.cancel();
                        _debounce = Timer(const Duration(milliseconds: 300), () => _apply(_copy(query: t)));
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Badge(
                    isLabelVisible: _activeFilters > 0,
                    label: Text('$_activeFilters'),
                    child: IconButton.filledTonal(onPressed: _openFilters, icon: const Icon(Icons.tune_rounded)),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      avatar: const Icon(Icons.bolt_rounded, size: 16, color: AppColors.success),
                      label: const Text('Online now'),
                      selected: _filter.onlineOnly,
                      showCheckmark: false,
                      onSelected: (v) => _apply(_copy(onlineOnly: v)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: const Text('All'),
                      selected: _filter.specialty == null,
                      showCheckmark: false,
                      onSelected: (_) => _apply(_copy(clearSpecialty: true)),
                    ),
                  ),
                  for (final s in _specialties)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(s),
                        selected: _filter.specialty == s,
                        showCheckmark: false,
                        onSelected: (_) => _apply(_copy(specialty: s)),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Doctor>>(
                future: _future,
                builder: (context, snap) {
                  if (snap.hasError) {
                    return EmptyState(icon: Icons.wifi_off_rounded, title: 'Could not load doctors', message: snap.error.toString());
                  }
                  if (!snap.hasData) return const SkeletonList(count: 5, height: 110);
                  final list = snap.data!;
                  if (list.isEmpty) {
                    return const EmptyState(icon: Icons.person_search_rounded, title: 'No doctors match', message: 'Try removing a filter.');
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => DoctorCard(doctor: list[i]),
                  );
                },
              ),
            ),
          ],
        ),
      );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.filter, required this.copy});
  final DoctorFilter filter;
  final Function copy;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String? _gender = widget.filter.gender;
  late String? _language = widget.filter.language;
  late double _maxFee = (widget.filter.maxFee ?? 20000).toDouble();
  late DoctorSort _sort = widget.filter.sort;

  static const _sortLabels = {
    DoctorSort.recommended: 'Recommended',
    DoctorSort.rating: 'Top rated',
    DoctorSort.priceLow: 'Lowest fee',
    DoctorSort.experience: 'Most experienced',
  };

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filters', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            const Text('Sort by', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final e in _sortLabels.entries)
                ChoiceChip(label: Text(e.value), selected: _sort == e.key, onSelected: (_) => setState(() => _sort = e.key)),
            ]),
            const SizedBox(height: 16),
            const Text('Doctor gender', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              for (final g in [null, 'Female', 'Male'])
                ChoiceChip(label: Text(g ?? 'Any'), selected: _gender == g, onSelected: (_) => setState(() => _gender = g)),
            ]),
            const SizedBox(height: 16),
            const Text('Language', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final l in [null, 'English', 'Pidgin', 'Yoruba', 'Igbo', 'Hausa'])
                ChoiceChip(label: Text(l ?? 'Any'), selected: _language == l, onSelected: (_) => setState(() => _language = l)),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              const Text('Max fee', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
              const Spacer(),
              Text(Fmt.money(_maxFee), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary)),
            ]),
            Slider(value: _maxFee, min: 3000, max: 20000, divisions: 17, onChanged: (v) => setState(() => _maxFee = v)),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(
                    context,
                    widget.copy(clearGender: true, clearLanguage: true, clearFee: true, sort: DoctorSort.recommended) as DoctorFilter,
                  ),
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(
                    context,
                    widget.copy(
                      gender: _gender,
                      clearGender: _gender == null,
                      language: _language,
                      clearLanguage: _language == null,
                      maxFee: _maxFee >= 20000 ? null : _maxFee.round(),
                      clearFee: _maxFee >= 20000,
                      sort: _sort,
                    ) as DoctorFilter,
                  ),
                  child: const Text('Apply'),
                ),
              ),
            ]),
          ],
        ),
      );
}
