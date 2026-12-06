import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../app/session_controller.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/launchers.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

/// Facility representative account: profile, facility, plan, team, support.
class FacilityAccountScreen extends StatefulWidget {
  const FacilityAccountScreen({super.key});

  @override
  State<FacilityAccountScreen> createState() => _FacilityAccountScreenState();
}

class _FacilityAccountScreenState extends State<FacilityAccountScreen> {
  late Future<FacilityWorkspace> _future = context.read<AppDependencies>().facilityOwner.workspace();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionController>().user;
    final deps = context.read<AppDependencies>();
    return Scaffold(
      appBar: AppBar(title: const Text('Account'), automaticallyImplyLeading: false),
      body: FutureBuilder<FacilityWorkspace>(
        future: _future,
        builder: (context, snap) {
          final ws = snap.data;
          final plan = deps.facilityOwner.plans.where((p) => p.id == (ws?.subscription?.planId ?? 'basic')).firstOrNull;
          final facilityName = ws?.facility?.name ?? ws?.application?.name;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              AppCard(
                child: Row(children: [
                  Avatar(name: user?.name ?? 'Facility', url: user?.avatarUrl, size: 58),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(user?.name ?? '', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.ink)),
                      Text(user?.phone ?? ''),
                      if (user?.email != null) Text(user!.email!, style: const TextStyle(fontSize: 12.5)),
                      const SizedBox(height: 6),
                      const Pill('Facility representative', icon: Icons.badge_rounded, dense: true),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 18),
              const SectionHeader('Facility'),
              _Group(children: [
                _Row(
                  icon: Icons.storefront_rounded,
                  title: facilityName == null || facilityName.isEmpty ? 'No facility yet' : facilityName,
                  subtitle: ws?.isLive == true
                      ? 'Live · ${ws!.facility!.category.label}'
                      : ws?.application == null
                          ? 'Register or claim your facility'
                          : 'Application: ${ws!.application!.status.label}',
                  onTap: () => context.go(ws?.isLive == true ? Routes.facListing : Routes.facHome),
                ),
                _Row(
                  icon: Icons.workspace_premium_rounded,
                  title: 'Plan: ${plan?.name ?? 'Basic'}',
                  subtitle: 'Compare Basic, Growth and Premium',
                  onTap: () async {
                    await context.push(Routes.facPlans);
                    if (mounted) setState(() => _future = deps.facilityOwner.workspace());
                  },
                ),
                _Row(
                  icon: Icons.group_add_rounded,
                  title: 'Team members',
                  subtitle: 'You (owner) · invite a pharmacist or manager',
                  onTap: () => showSnack(context, 'Invite sent (demo). They can manage hours and reply to reviews.'),
                ),
                _Row(
                  icon: Icons.account_tree_rounded,
                  title: 'Branches',
                  subtitle: plan?.id == 'premium' ? 'Manage all your locations' : 'Available on Premium',
                  trailing: plan?.id == 'premium' ? null : const Pill('Premium', color: AppColors.amber, dense: true),
                  onTap: () => plan?.id == 'premium' ? showSnack(context, 'Branch management opens here.') : context.push(Routes.facPlans),
                ),
              ]),
              const SizedBox(height: 18),
              const SectionHeader('Support'),
              _Group(children: [
                _Row(
                  icon: Icons.chat_rounded,
                  title: 'WhatsApp support',
                  subtitle: 'Talk to our facility team',
                  onTap: () => Launch.whatsapp(context, AppConfig.supportWhatsApp, 'Hello CareNear, I need help with my facility listing.'),
                ),
                _Row(icon: Icons.description_rounded, title: 'Facility terms', onTap: () => showSnack(context, 'Opens carenear.ng/facility-terms')),
                _Row(icon: Icons.privacy_tip_rounded, title: 'Privacy policy', onTap: () => showSnack(context, 'Opens carenear.ng/privacy')),
              ]),
              const SizedBox(height: 22),
              OutlinedButton.icon(
                onPressed: () => context.read<SessionController>().logout(),
                icon: const Icon(Icons.logout_rounded, color: AppColors.emergency),
                label: const Text('Log out', style: TextStyle(color: AppColors.emergency)),
              ),
              const SizedBox(height: 16),
              Center(
                child: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  const Text('CareNear for facilities · v1.0.0', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                  if (deps.isDemo) const Pill('Demo data', color: AppColors.amber, dense: true),
                ]),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: EdgeInsets.zero,
        child: Column(children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1) const Divider(height: 1, indent: 56),
          ],
        ]),
      );
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, this.subtitle, this.trailing, required this.onTap});
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: trailing ?? const Icon(Icons.chevron_right_rounded),
      );
}
