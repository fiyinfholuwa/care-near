import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';

/// Payout request. Returns the created payout, or null if cancelled.
Future<Payout?> showPayoutSheet(BuildContext context, {required EarningsSummary summary}) =>
    showModalBottomSheet<Payout>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PayoutSheet(summary),
    );

class _PayoutSheet extends StatefulWidget {
  const _PayoutSheet(this.summary);
  final EarningsSummary summary;

  @override
  State<_PayoutSheet> createState() => _PayoutSheetState();
}

class _PayoutSheetState extends State<_PayoutSheet> {
  late final _amount = TextEditingController(text: '${widget.summary.availableBalance}');
  bool _loading = false;
  String? _error;
  Payout? _done;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  String? _validate(int? v) {
    if (v == null) return 'Enter an amount';
    if (v < widget.summary.minPayout) return 'Minimum payout is ${Fmt.money(widget.summary.minPayout)}';
    if (v > widget.summary.availableBalance) return 'More than your available balance';
    return null;
  }

  Future<void> _submit() async {
    final v = int.tryParse(_amount.text);
    final err = _validate(v);
    setState(() => _error = err);
    if (err != null) return;

    setState(() => _loading = true);
    try {
      final p = await context.read<AppDependencies>().practice.requestPayout(v!);
      if (mounted) setState(() => _done = p);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 24),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _done == null ? _form() : _success(_done!),
        ),
      );

  Widget _form() => Column(
        key: const ValueKey('form'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Request payout', style: Theme.of(context).textTheme.titleLarge),
          Text('Available ${Fmt.money(widget.summary.availableBalance)}'),
          const SizedBox(height: 16),
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            decoration: InputDecoration(prefixText: '₦ ', errorText: _error, labelText: 'Amount'),
          ),
          const SizedBox(height: 12),
          const InfoBanner(
            icon: Icons.account_balance_rounded,
            text: 'Paid to GTBank ••••4821. Funds arrive within 72 hours of your request.',
          ),
          const SizedBox(height: 20),
          LoadingButton(label: 'Request payout', loading: _loading, onPressed: _submit),
        ],
      );

  Widget _success(Payout p) => Column(
        key: const ValueKey('done'),
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircleAvatar(radius: 32, backgroundColor: AppColors.successSoft, child: Icon(Icons.check_rounded, color: AppColors.success, size: 36)),
          const SizedBox(height: 14),
          Text('${Fmt.money(p.amount)} on its way', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text('Arrives by ${Fmt.dateTime(p.expectedBy)}', textAlign: TextAlign.center),
          const SizedBox(height: 20),
          FilledButton(onPressed: () => Navigator.pop(context, p), child: const Text('Done')),
        ],
      );
}
