import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import 'triage_screen.dart';
import 'widgets/payment_method_picker.dart';

/// PRD §7.2 step 3: pay or use wallet. Server-verified and idempotent.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.draft});
  final ConsultDraft draft;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PaymentMethod _method = PaymentMethod.wallet;
  int? _balance;
  bool _paying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    context.read<AppDependencies>().payments.wallet().then((w) {
      if (mounted) setState(() => _balance = w.balance);
    });
  }

  Future<void> _pay() async {
    setState(() {
      _paying = true;
      _error = null;
    });
    try {
      final res = await context.read<AppDependencies>().payments.pay(
            amount: widget.draft.fee,
            method: _method,
            purpose: 'Instant consult',
            idempotencyKey: '${widget.draft.draftId}_${_method.name}',
          );
      if (!mounted) return;
      if (!res.isSuccess) {
        setState(() => _error = res.message ?? 'Payment failed. You have not been charged.');
        return;
      }
      context.pushReplacement(Routes.waiting, extra: widget.draft.paid(res.reference));
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.draft;
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const ConsultSteps(current: 1),
          const SizedBox(height: 20),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(12)),
                    child: Icon(d.channel.icon, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Instant ${d.channel.label.toLowerCase()}', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 16)),
                      Text('${d.result.suggestedSpecialty ?? 'General Practice'}${d.forName == null ? '' : ' · for ${d.forName}'}'),
                    ]),
                  ),
                ]),
                const Divider(height: 28),
                _Line('Consultation', Fmt.money(d.fee)),
                const _Line('72h follow-up chat', 'Free'),
                const _Line('Service fee', '₦0'),
                const Divider(height: 24),
                _Line('Total', Fmt.money(d.fee), bold: true),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const InfoBanner(
            icon: Icons.shield_rounded,
            color: AppColors.primary,
            text: 'If no doctor connects or the call fails, you get a full credit or refund.',
          ),
          const SizedBox(height: 20),
          const SectionHeader('Pay with'),
          PaymentMethodPicker(
            value: _method,
            walletBalance: _balance == null ? null : Fmt.money(_balance!),
            onChanged: (m) => setState(() => _method = m),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            InfoBanner(text: _error!, color: AppColors.emergency, icon: Icons.error_outline_rounded),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: LoadingButton(label: 'Pay ${Fmt.money(d.fee)}', icon: Icons.lock_rounded, loading: _paying, onPressed: _pay),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.bold = false});
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500, color: AppColors.ink, fontSize: bold ? 17 : 14);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [Text(label, style: style), const Spacer(), Text(value, style: style)]),
    );
  }
}
