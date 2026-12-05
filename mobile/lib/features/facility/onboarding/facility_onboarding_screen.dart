import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../app/session_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import 'onboarding_controller.dart';
import 'steps/basics_step.dart';
import 'steps/documents_step.dart';
import 'steps/location_step.dart';
import 'steps/review_step.dart';
import 'steps/services_step.dart';
import 'steps/start_step.dart';

/// PRD §5.5: guided onboarding for pharmacies, hospitals, clinics and labs —
/// register a new facility or claim an existing listing, then submit for
/// admin verification.
class FacilityOnboardingScreen extends StatefulWidget {
  const FacilityOnboardingScreen({super.key, this.initialKind});
  final ApplicationKind? initialKind;

  @override
  State<FacilityOnboardingScreen> createState() => _FacilityOnboardingScreenState();
}

class _FacilityOnboardingScreenState extends State<FacilityOnboardingScreen> {
  late final OnboardingController _c = OnboardingController(
    context.read<AppDependencies>().facilityOwner,
    context.read<SessionController>().location.point,
    initialKind: widget.initialKind,
  )..init();

  bool _busy = false;
  FacilityApplication? _submitted;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _exit() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.facHome);
    }
  }

  Future<void> _back() async {
    if (_c.step == OnboardingStep.start || (_c.resumed && _c.step == OnboardingStep.basics)) {
      await _c.save();
      if (mounted) _exit();
    } else {
      _c.back();
    }
  }

  Future<void> _continue() async {
    final blocker = _c.blocker;
    if (blocker != null) return showSnack(context, blocker);
    setState(() => _busy = true);
    try {
      if (_c.step == OnboardingStep.location && !_c.isClaim) {
        final dupes = await _c.duplicates();
        if (!mounted) return;
        if (dupes.isNotEmpty) {
          final picked = await _showDuplicates(dupes);
          if (!mounted) return;
          if (picked != null) {
            _c.claim(picked);
            _c.goTo(OnboardingStep.basics);
            showSnack(context, 'Switched to claiming ${picked.name}');
            return;
          }
        }
      }
      if (_c.step == OnboardingStep.review) {
        final app = await _c.submit();
        if (mounted) setState(() => _submitted = app);
        return;
      }
      await _c.next();
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// PRD §5.5: "The system must detect potential duplicate facility records."
  Future<Facility?> _showDuplicates(List<DuplicateCandidate> dupes) => showModalBottomSheet<Facility>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (s) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Is one of these yours?', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                const Text('We found listings that look similar. Claiming avoids a duplicate on the map and keeps your reviews.'),
                const SizedBox(height: 14),
                for (final d in dupes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        AppImage(d.facility.photos.firstOrNull, width: 52, height: 52, radius: 12, fallbackIcon: d.facility.category.icon),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(d.facility.name, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                            Text(d.facility.address, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5)),
                            const SizedBox(height: 4),
                            Pill('${d.reason} · ${Fmt.distance(d.distanceMeters)}', color: AppColors.amber, dense: true),
                          ]),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.tonal(
                          style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                          onPressed: () => Navigator.pop(s, d.facility),
                          child: const Text('Claim'),
                        ),
                      ]),
                    ),
                  ),
                const SizedBox(height: 4),
                OutlinedButton(onPressed: () => Navigator.pop(s), child: const Text('No, mine is different')),
              ],
            ),
          ),
        ),
      );

  Widget _body() => switch (_c.step) {
        OnboardingStep.start => StartStep(c: _c),
        OnboardingStep.basics => BasicsStep(c: _c),
        OnboardingStep.location => LocationStep(c: _c),
        OnboardingStep.services => ServicesStep(c: _c),
        OnboardingStep.documents => DocumentsStep(c: _c),
        OnboardingStep.review => ReviewStep(c: _c),
      };

  @override
  Widget build(BuildContext context) {
    if (_submitted != null) return _SubmittedView(application: _submitted!);
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) {
        if (_c.loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        final last = _c.step == OnboardingStep.review;
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _back();
          },
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: _back),
              title: Text(_c.isClaim ? 'Claim your listing' : 'Register your facility'),
              actions: [
                TextButton(
                  onPressed: () async {
                    await _c.save();
                    if (!context.mounted) return;
                    showSnack(context, 'Saved. You can continue any time.');
                    _exit();
                  },
                  child: const Text('Save & exit'),
                ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(58),
                child: _ProgressHeader(step: _c.step, total: _c.stepCount),
              ),
            ),
            body: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: KeyedSubtree(key: ValueKey(_c.step), child: _body()),
            ),
            bottomNavigationBar: SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.border))),
                child: Row(children: [
                  if (_c.step != OnboardingStep.start)
                    Expanded(child: OutlinedButton(onPressed: _busy ? null : _back, child: const Text('Back'))),
                  if (_c.step != OnboardingStep.start) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: LoadingButton(
                      label: last ? 'Submit for review' : 'Continue',
                      icon: last ? Icons.send_rounded : null,
                      loading: _busy,
                      onPressed: _c.blocker == null ? _continue : () => showSnack(context, _c.blocker!),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.step, required this.total});
  final OnboardingStep step;
  final int total;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text('Step ${step.index + 1} of $total', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(step.title,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 15)),
              ),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              for (var i = 0; i < total; i++) ...[
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 5,
                    decoration: BoxDecoration(
                      color: i <= step.index ? AppColors.primary : AppColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                if (i < total - 1) const SizedBox(width: 4),
              ],
            ]),
          ],
        ),
      );
}

class _SubmittedView extends StatelessWidget {
  const _SubmittedView({required this.application});
  final FacilityApplication application;

  @override
  Widget build(BuildContext context) {
    final due = application.reviewDueBy;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          children: [
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: .5, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: const BoxDecoration(gradient: AppColors.heroGradient, shape: BoxShape.circle),
                  child: const Icon(Icons.mark_email_read_rounded, color: Colors.white, size: 56),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Submitted for review', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'We aim to verify ${application.name} within 72 hours'
              '${due == null ? '' : ' (by ${Fmt.dateTime(due)})'}. We will notify you by SMS and in the app.',
              textAlign: TextAlign.center,
              style: const TextStyle(height: 1.45),
            ),
            const SizedBox(height: 28),
            const SectionHeader('What happens next'),
            const _NextStep(n: 1, title: 'Licence check', body: 'A verification officer checks your documents against the regulator’s register.'),
            const _NextStep(n: 2, title: 'Location check', body: 'We confirm your pin and hours — sometimes with a quick call or a field visit.'),
            const _NextStep(n: 3, title: 'You go live', body: 'Your listing appears with the Verified badge, and patients nearby can find, call and walk to you.'),
            const SizedBox(height: 24),
            FilledButton(onPressed: () => context.go(Routes.facHome), child: const Text('Go to my dashboard')),
          ],
        ),
      ),
    );
  }
}

class _NextStep extends StatelessWidget {
  const _NextStep({required this.n, required this.title, required this.body});
  final int n;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: AppColors.mint,
            child: Text('$n', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primaryDark)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
              const SizedBox(height: 2),
              Text(body, style: const TextStyle(height: 1.4)),
            ]),
          ),
        ]),
      );
}
