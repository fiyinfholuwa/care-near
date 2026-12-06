import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import '../../patient/consult/widgets/payment_method_picker.dart';

/// HN-005 / PRD §6.2: Basic, Growth and Premium facility plans.
class FacilityPlansScreen extends StatefulWidget {
  const FacilityPlansScreen({super.key});

  @override
  State<FacilityPlansScreen> createState() => _FacilityPlansScreenState();
}

class _FacilityPlansScreenState extends State<FacilityPlansScreen> {
  late final Future<FacilityWorkspace> _future = context.read<AppDependencies>().facilityOwner.workspace();
  String? _busyPlan;

  Future<void> _choose(FacilityPlan plan) async {
    var method = PaymentMethod.card;
    if (plan.pricePerMonth > 0) {
      final ok = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (c) => StatefulBuilder(
          builder: (c, setSheet) => SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('${plan.name} plan', style: Theme.of(c).textTheme.titleLarge),
                Text('${Fmt.money(plan.pricePerMonth)} per month · cancel any time'),
                const SizedBox(height: 16),
                PaymentMethodPicker(value: method, onChanged: (m) => setSheet(() => method = m)),
                const SizedBox(height: 8),
                FilledButton(onPressed: () => Navigator.pop(c, true), child: Text('Pay ${Fmt.money(plan.pricePerMonth)}')),
              ]),
            ),
          ),
        ),
      );
      if (ok != true) return;
    }
    if (!mounted) return;
    setState(() => _busyPlan = plan.id);
    try {
      await context.read<AppDependencies>().facilityOwner.subscribe(plan.id, method);
      if (!mounted) return;
      showSnack(context, 'You are now on ${plan.name}');
      context.pop();
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _busyPlan = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plans = context.read<AppDependencies>().facilityOwner.plans;
    return Scaffold(
      appBar: AppBar(title: const Text('Plans')),
      body: FutureBuilder<FacilityWorkspace>(
        future: _future,
        builder: (context, snap) {
          final current = snap.data?.subscription?.planId ?? 'basic';
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              const InfoBanner(
                icon: Icons.balance_rounded,
                color: AppColors.primary,
                text: "Subscriptions never grant verified status or change how we rank results for patients' care.",
              ),
              const SizedBox(height: 16),
              for (final p in plans)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _PlanCard(
                    plan: p,
                    current: p.id == current,
                    busy: _busyPlan == p.id,
                    onChoose: _busyPlan == null ? () => _choose(p) : null,
                  ),
                ),
              if (snap.data?.subscription != null)
                Text('Current plan renews ${Fmt.dateLong(snap.data!.subscription!.renewsAt)}.', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5)),
            ],
          );
        },
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan, required this.current, required this.busy, required this.onChoose});
  final FacilityPlan plan;
  final bool current;
  final bool busy;
  final VoidCallback? onChoose;

  @override
  Widget build(BuildContext context) {
    final dark = plan.highlight;
    final fg = dark ? Colors.white : AppColors.ink;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: dark ? AppColors.heroGradient : null,
        color: dark ? null : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: dark ? null : Border.all(color: current ? AppColors.primary : AppColors.border, width: current ? 2 : 1),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(plan.name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: fg)),
          const SizedBox(width: 8),
          if (plan.highlight) const Pill('Most popular', filled: true, color: AppColors.amber, dense: true),
          const Spacer(),
          if (current) Pill('Current', filled: true, color: dark ? Colors.white24 : AppColors.primary, dense: true),
        ]),
        const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(plan.pricePerMonth == 0 ? 'Free' : Fmt.money(plan.pricePerMonth), style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: fg)),
          if (plan.pricePerMonth > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 6, left: 4),
              child: Text('/month', style: TextStyle(color: dark ? Colors.white70 : AppColors.inkSoft)),
            ),
        ]),
        const SizedBox(height: 12),
        for (final f in plan.features)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.check_circle_rounded, size: 18, color: dark ? AppColors.mint : AppColors.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(f, style: TextStyle(color: fg, height: 1.3))),
            ]),
          ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: current
              ? OutlinedButton(
                  onPressed: null,
                  style: OutlinedButton.styleFrom(side: BorderSide(color: dark ? Colors.white38 : AppColors.border)),
                  child: Text('Your plan', style: TextStyle(color: dark ? Colors.white70 : AppColors.muted)),
                )
              : FilledButton(
                  style: dark ? FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.primaryDark) : null,
                  onPressed: onChoose,
                  child: busy
                      ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4, color: dark ? AppColors.primary : Colors.white))
                      : Text(plan.pricePerMonth == 0 ? 'Switch to Basic' : 'Choose ${plan.name}'),
                ),
        ),
      ]),
    );
  }
}
