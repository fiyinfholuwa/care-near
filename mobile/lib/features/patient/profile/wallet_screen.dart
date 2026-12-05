import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

/// PRD §8.1 Payments and wallet.
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  late Future<Wallet> _future = context.read<AppDependencies>().payments.wallet();

  Future<void> _topUp() async {
    final wallet = await showModalBottomSheet<Wallet>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _TopUpSheet(),
    );
    if (wallet != null && mounted) {
      setState(() => _future = Future.value(wallet));
      showSnack(context, 'Wallet topped up. New balance ${Fmt.money(wallet.balance)}');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Wallet & payments')),
        body: FutureBuilder<Wallet>(
          future: _future,
          builder: (context, snap) {
            if (snap.hasError) return EmptyState(icon: Icons.wifi_off_rounded, title: 'Could not load wallet', message: snap.error.toString());
            if (!snap.hasData) return const SkeletonList(count: 4);
            final w = snap.data!;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                _BalanceCard(balance: w.balance, onTopUp: _topUp),
                const SizedBox(height: 24),
                const SectionHeader('Payment methods'),
                Card(
                  child: Column(children: [
                    for (final m in [PaymentMethod.card, PaymentMethod.transfer, PaymentMethod.ussd]) ...[
                      ListTile(
                        leading: Icon(m.icon, color: AppColors.primary),
                        title: Text(m.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(switch (m) {
                          PaymentMethod.card => 'Visa •••• 4242',
                          PaymentMethod.transfer => 'Pay to a one-time account number',
                          _ => 'Dial *737# and follow the prompts',
                        }),
                        trailing: m == PaymentMethod.card ? const Pill('Default', dense: true) : null,
                      ),
                      if (m != PaymentMethod.ussd) const Divider(indent: 56),
                    ],
                  ]),
                ),
                const SizedBox(height: 24),
                const SectionHeader('Transactions'),
                if (w.transactions.isEmpty) const Text('No transactions yet'),
                Card(
                  child: Column(children: [
                    for (var i = 0; i < w.transactions.length; i++) ...[
                      if (i > 0) const Divider(indent: 56),
                      _TxTile(tx: w.transactions[i]),
                    ],
                  ]),
                ),
              ],
            );
          },
        ),
      );
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance, required this.onTopUp});
  final int balance;
  final VoidCallback onTopUp;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppColors.heroGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: .3), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(children: [
              Icon(Icons.account_balance_wallet_rounded, color: Colors.white70, size: 18),
              SizedBox(width: 6),
              Text('CareNear wallet', style: TextStyle(color: Colors.white70)),
            ]),
            const SizedBox(height: 10),
            Text(Fmt.money(balance), style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('Refunds and dropped-call credits land here.', style: TextStyle(color: Colors.white70, fontSize: 12.5)),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.primaryDark, minimumSize: const Size(0, 46)),
              onPressed: onTopUp,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Top up'),
            ),
          ],
        ),
      );
}

class _TxTile extends StatelessWidget {
  const _TxTile({required this.tx});
  final WalletTransaction tx;

  @override
  Widget build(BuildContext context) {
    final (icon, color, sign) = switch (tx.type) {
      TransactionType.credit => (Icons.south_west_rounded, AppColors.success, '+'),
      TransactionType.refund => (Icons.replay_rounded, AppColors.info, '+'),
      TransactionType.debit => (Icons.north_east_rounded, AppColors.ink, '−'),
    };
    return ListTile(
      leading: CircleAvatar(backgroundColor: color.withValues(alpha: .1), child: Icon(icon, color: color, size: 20)),
      title: Text(tx.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Text(Fmt.dateTime(tx.date), style: const TextStyle(fontSize: 12)),
      trailing: Text('$sign${Fmt.money(tx.amount)}', style: TextStyle(fontWeight: FontWeight.w800, color: color)),
    );
  }
}

class _TopUpSheet extends StatefulWidget {
  const _TopUpSheet();

  @override
  State<_TopUpSheet> createState() => _TopUpSheetState();
}

class _TopUpSheetState extends State<_TopUpSheet> {
  int _amount = 5000;
  PaymentMethod _method = PaymentMethod.card;
  bool _loading = false;

  Future<void> _pay() async {
    setState(() => _loading = true);
    try {
      final w = await context.read<AppDependencies>().payments.topUp(_amount, _method);
      if (mounted) Navigator.pop(context, w);
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        showSnack(context, e.toString(), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Top up wallet', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in [2000, 5000, 10000, 20000])
                  ChoiceChip(
                    label: Text(Fmt.money(a)),
                    selected: _amount == a,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _amount = a),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Pay with', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
            RadioGroup<PaymentMethod>(
              groupValue: _method,
              onChanged: (v) => setState(() => _method = v!),
              child: Column(children: [
                for (final m in PaymentMethod.values.where((m) => m != PaymentMethod.wallet))
                  RadioListTile<PaymentMethod>(
                    value: m,
                    contentPadding: EdgeInsets.zero,
                    secondary: Icon(m.icon, color: AppColors.primary),
                    title: Text(m.label),
                  ),
              ]),
            ),
            const SizedBox(height: 8),
            LoadingButton(label: 'Pay ${Fmt.money(_amount)}', loading: _loading, onPressed: _pay),
            const SizedBox(height: 8),
            const Center(
              child: Text('Secured by Paystack · verified on our server', style: TextStyle(fontSize: 12, color: AppColors.muted)),
            ),
          ],
        ),
      );
}
