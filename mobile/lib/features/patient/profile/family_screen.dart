import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

/// TM-11: family profiles under one account (up to 6 dependants).
class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key});

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  late Future<List<FamilyMember>> _future = _load();

  Future<List<FamilyMember>> _load() => context.read<AppDependencies>().profile.family();

  Future<void> _add() async {
    final added = await showModalBottomSheet<FamilyMember>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _AddSheet(),
    );
    if (added != null && mounted) {
      showSnack(context, '${added.name} added to your family.');
      setState(() => _future = _load());
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Family profiles')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _add,
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: const Text('Add dependant'),
        ),
        body: FutureBuilder<List<FamilyMember>>(
          future: _future,
          builder: (context, snap) {
            if (!snap.hasData) return const SkeletonList(count: 3, height: 76);
            final list = snap.data!;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              children: [
                InfoBanner(
                  icon: Icons.family_restroom_rounded,
                  color: AppColors.primary,
                  text: 'Up to 6 dependants on one account (${list.length}/6 used). Book consults and keep records for each of them.',
                ),
                const SizedBox(height: 16),
                if (list.isEmpty)
                  const EmptyState(icon: Icons.group_add_rounded, title: 'No dependants yet', message: 'Add your children or parents to manage their care.'),
                for (final m in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      child: Row(
                        children: [
                          Avatar(name: m.name, url: m.avatarUrl, size: 50),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.name, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 15)),
                                Text('${m.relation} · ${m.age} yrs', style: const TextStyle(fontSize: 13)),
                              ],
                            ),
                          ),
                          if (m.age < 18) const Pill('Minor', color: AppColors.info, dense: true),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      );
}

class _AddSheet extends StatefulWidget {
  const _AddSheet();

  @override
  State<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<_AddSheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _age = TextEditingController();
  String _relation = 'Child';
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final m = await context.read<AppDependencies>().profile.addFamilyMember(_name.text.trim(), _relation, int.parse(_age.text));
      if (mounted) Navigator.pop(context, m);
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        showSnack(context, e.toString(), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 24),
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add a dependant', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Full name'),
                validator: (v) => (v == null || v.trim().length < 3) ? 'Enter their name' : null,
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _relation,
                    decoration: const InputDecoration(labelText: 'Relation'),
                    items: const ['Child', 'Spouse', 'Mother', 'Father', 'Sibling', 'Other']
                        .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                        .toList(),
                    onChanged: (v) => setState(() => _relation = v!),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 100,
                  child: TextFormField(
                    controller: _age,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'Age'),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      return (n == null || n > 120) ? 'Age?' : null;
                    },
                  ),
                ),
              ]),
              const SizedBox(height: 20),
              LoadingButton(label: 'Add to family', loading: _loading, onPressed: _save),
            ],
          ),
        ),
      );
}
