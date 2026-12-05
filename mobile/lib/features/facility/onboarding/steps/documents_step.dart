import 'package:flutter/material.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/models.dart';
import '../onboarding_controller.dart';

/// Step 5: licences and documents required for this category.
class DocumentsStep extends StatefulWidget {
  const DocumentsStep({super.key, required this.c});
  final OnboardingController c;

  @override
  State<DocumentsStep> createState() => _DocumentsStepState();
}

class _DocumentsStepState extends State<DocumentsStep> {
  final Set<FacilityDocType> _uploading = {};

  OnboardingController get c => widget.c;

  Future<void> _upload(FacilityDocType type) async {
    final source = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (s) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(type.label, style: Theme.of(context).textTheme.titleMedium),
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera_rounded, color: AppColors.primary),
            title: const Text('Take a photo'),
            subtitle: const Text('Flat surface, good light, all corners visible'),
            onTap: () => Navigator.pop(s, 'jpg'),
          ),
          ListTile(
            leading: const Icon(Icons.upload_file_rounded, color: AppColors.primary),
            title: const Text('Choose a file'),
            subtitle: const Text('PDF, JPG or PNG up to 10 MB'),
            onTap: () => Navigator.pop(s, 'pdf'),
          ),
        ]),
      ),
    );
    if (source == null || !mounted) return;
    setState(() => _uploading.add(type));
    try {
      await c.upload(type, '${type.name}.$source');
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _uploading.remove(type));
    }
  }

  @override
  Widget build(BuildContext context) {
    final required = FacilityDocType.requiredFor(c.app.category, claim: c.isClaim);
    final done = required.where((t) => c.app.documents.any((d) => d.type == t)).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const InfoBanner(
          icon: Icons.shield_rounded,
          color: AppColors.primary,
          text: 'We check documents against the PCN, MDCN, MLSCN and HEFAMAA registers. '
              'Only verified listings get the badge patients trust.',
        ),
        const SizedBox(height: 16),
        Row(children: [
          Text('$done of ${required.length} uploaded', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
          const Spacer(),
          Text(c.app.category.label, style: TextStyle(color: c.app.category.color, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: required.isEmpty ? 1 : done / required.length, minHeight: 6, backgroundColor: AppColors.border),
        ),
        const SizedBox(height: 16),
        for (final t in required)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _DocRow(
              type: t,
              doc: c.app.documents.where((d) => d.type == t).firstOrNull,
              uploading: _uploading.contains(t),
              onUpload: () => _upload(t),
            ),
          ),
        const SizedBox(height: 4),
        const Text('Your documents are encrypted and only seen by our verification officers.', style: TextStyle(fontSize: 12.5)),
      ],
    );
  }
}

class _DocRow extends StatelessWidget {
  const _DocRow({required this.type, required this.doc, required this.uploading, required this.onUpload});
  final FacilityDocType type;
  final UploadedDocument? doc;
  final bool uploading;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    final done = doc != null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: done ? AppColors.successSoft.withValues(alpha: .55) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: done ? AppColors.success.withValues(alpha: .4) : AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: done ? AppColors.success : AppColors.mint, borderRadius: BorderRadius.circular(12)),
            child: Icon(done ? Icons.check_rounded : Icons.description_outlined, color: done ? Colors.white : AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(type.label, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
              const SizedBox(height: 2),
              Text(done ? '${doc!.fileName} · ${Fmt.relative(doc!.uploadedAt)}' : type.hint,
                  style: TextStyle(fontSize: 12.5, color: done ? AppColors.success : AppColors.inkSoft)),
            ]),
          ),
          const SizedBox(width: 8),
          if (uploading)
            const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.4))
          else
            TextButton(onPressed: onUpload, child: Text(done ? 'Replace' : 'Upload')),
        ],
      ),
    );
  }
}
