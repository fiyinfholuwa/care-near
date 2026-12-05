import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../app/session_controller.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/launchers.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import 'widgets/profile_sheets.dart';

/// PRD §8.1 Profile and family, payments, settings and support.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Wallet> _wallet = context.read<AppDependencies>().payments.wallet();
  bool _biometric = true;

  @override
  Widget build(BuildContext context) {
    final deps = context.read<AppDependencies>();
    final user = context.watch<SessionController>().user;
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, title: const Text('Profile')),
      body: RefreshIndicator(
        onRefresh: () async => setState(() => _wallet = deps.payments.wallet()),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            AppCard(
              child: Row(
                children: [
                  Avatar(name: user?.name ?? '?', url: user?.avatarUrl, size: 64),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.name ?? '', style: Theme.of(context).textTheme.titleLarge),
                        Text(user?.phone ?? '', style: const TextStyle(fontSize: 13)),
                        if (user?.email != null) Text(user!.email!, style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _WalletTeaser(future: _wallet),
            _Group('Health', [
              _Item(Icons.folder_shared_rounded, 'Health records', 'Allergies, vitals, lab results', () => context.push(Routes.records)),
              _Item(Icons.receipt_long_rounded, 'Prescriptions', 'Active and past', () => context.push(Routes.prescriptions)),
              _Item(Icons.family_restroom_rounded, 'Family profiles', 'Up to 6 dependants', () => context.push(Routes.family)),
            ]),
            _Group('Payments', [
              _Item(Icons.account_balance_wallet_rounded, 'Wallet & payments', 'Top up, receipts, methods', () => context.push(Routes.wallet)),
              _Item(Icons.workspace_premium_rounded, 'Plans', 'Individual and family subscriptions', () => showPlansSheet(context, deps.payments.plans)),
            ]),
            _Group('Safety', [
              _Item(Icons.contact_emergency_rounded, 'Emergency contacts', 'Who we alert in an emergency', () => showEmergencyContactsSheet(context)),
              _Item(Icons.emergency_rounded, 'Emergency', 'Nearest emergency facility', () => context.push(Routes.emergency), color: AppColors.emergency),
            ]),
            _Group('Settings', [
              _Item(Icons.notifications_rounded, 'Notifications', null, () => context.push(Routes.notifications)),
              _Item(Icons.translate_rounded, 'Language', 'English', () => showLanguageSheet(context)),
              _SwitchItem(
                icon: Icons.fingerprint_rounded,
                title: 'Biometric lock',
                value: _biometric,
                onChanged: (v) => setState(() => _biometric = v),
              ),
              _Item(Icons.privacy_tip_rounded, 'Privacy & data', 'Export or delete your data', () => showPrivacySheet(context)),
            ]),
            _Group('Support', [
              _Item(Icons.chat_rounded, 'WhatsApp support', 'We reply within 5 minutes',
                  () => Launch.whatsapp(context, AppConfig.supportWhatsApp, 'Hi CareNear, I need help with…')),
              _Item(Icons.help_rounded, 'FAQs', null, () => showFaqSheet(context)),
              _Item(Icons.flag_rounded, 'Report a problem', null, () => showReportProblemSheet(context)),
            ]),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.emergency),
              onPressed: () => context.read<SessionController>().logout(),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Log out'),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('CareNear v1.0.0', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                if (deps.isDemo) ...[
                  const SizedBox(width: 8),
                  const Pill('Demo data', icon: Icons.science_rounded, color: AppColors.amber, dense: true),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletTeaser extends StatelessWidget {
  const _WalletTeaser({required this.future});
  final Future<Wallet> future;

  @override
  Widget build(BuildContext context) => Material(
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: const BoxDecoration(gradient: AppColors.heroGradient),
          child: InkWell(
            onTap: () => context.push(Routes.wallet),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.account_balance_wallet_rounded, color: Colors.white),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('Wallet balance', style: TextStyle(color: Colors.white70))),
                  FutureBuilder<Wallet>(
                    future: future,
                    builder: (_, s) => Text(
                      s.hasData ? Fmt.money(s.data!.balance) : '…',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white70),
                ],
              ),
            ),
          ),
        ),
      );
}

class _Group extends StatelessWidget {
  const _Group(this.title, this.items);
  final String title;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(title.toUpperCase(),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.muted, letterSpacing: .8)),
            ),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const Divider(indent: 56),
                    items[i],
                  ],
                ],
              ),
            ),
          ],
        ),
      );
}

class _Item extends StatelessWidget {
  const _Item(this.icon, this.title, this.subtitle, this.onTap, {this.color = AppColors.primary});
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withValues(alpha: .1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
        subtitle: subtitle == null ? null : Text(subtitle!, style: const TextStyle(fontSize: 12.5)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
      );
}

class _SwitchItem extends StatelessWidget {
  const _SwitchItem({required this.icon, required this.title, required this.value, required this.onChanged});
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
        value: value,
        onChanged: onChanged,
        secondary: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: .1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
      );
}
