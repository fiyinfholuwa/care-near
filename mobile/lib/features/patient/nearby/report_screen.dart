import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

/// GEO-S3: choose the issue, attach a photo and submit in under 30 seconds.
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, required this.facilityId, this.facilityName});
  final String facilityId;
  final String? facilityName;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  ReportIssue? _issue;
  final _note = TextEditingController();
  bool _photo = false;
  bool _loading = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      await context.read<AppDependencies>().facilities.report(FacilityReport(
            facilityId: widget.facilityId,
            issue: _issue!,
            note: _note.text.trim().isEmpty ? null : _note.text.trim(),
            photoPath: _photo ? 'photo.jpg' : null,
          ));
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          icon: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 48),
          title: const Text('Thanks for the report'),
          content: const Text('Our data team will check it shortly. Reports like yours keep the map trustworthy.'),
          actions: [FilledButton(onPressed: () => Navigator.pop(c), child: const Text('Done'))],
        ),
      );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Report wrong info')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.facilityName != null)
              Text(widget.facilityName!, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text('What is wrong?'),
            const SizedBox(height: 12),
            for (final i in ReportIssue.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _IssueTile(issue: i, selected: _issue == i, onTap: () => setState(() => _issue = i)),
              ),
            const SizedBox(height: 8),
            TextField(
              controller: _note,
              maxLines: 3,
              decoration: const InputDecoration(hintText: 'Add details (optional), e.g. "They now close at 9pm"'),
            ),
            const SizedBox(height: 12),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setState(() => _photo = !_photo),
              child: Container(
                height: 90,
                decoration: BoxDecoration(
                  color: _photo ? AppColors.mint : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _photo ? AppColors.primary : AppColors.border),
                ),
                alignment: Alignment.center,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(_photo ? Icons.check_circle_rounded : Icons.add_a_photo_outlined, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(_photo ? 'Photo attached' : 'Attach a photo', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryDark)),
                ]),
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: LoadingButton(label: 'Submit report', loading: _loading, onPressed: _issue == null ? null : _submit),
          ),
        ),
      );
}

class _IssueTile extends StatelessWidget {
  const _IssueTile({required this.issue, required this.selected, required this.onTap});
  final ReportIssue issue;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: selected ? AppColors.mint : Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: selected ? AppColors.primary : AppColors.border),
            ),
            child: Row(children: [
              Expanded(child: Text(issue.label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink))),
              Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                  color: selected ? AppColors.primary : AppColors.muted),
            ]),
          ),
        ),
      );
}
