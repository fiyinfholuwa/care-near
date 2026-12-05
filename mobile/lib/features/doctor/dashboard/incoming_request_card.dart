import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';

/// DR-S1: an instant request with triage summary and a 60-second window to
/// accept before it is reassigned.
class IncomingRequestCard extends StatefulWidget {
  const IncomingRequestCard({
    super.key,
    required this.request,
    required this.onAccept,
    required this.onDecline,
    required this.onTimeout,
  });

  final ConsultRequest request;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback onTimeout;

  @override
  State<IncomingRequestCard> createState() => _IncomingRequestCardState();
}

class _IncomingRequestCardState extends State<IncomingRequestCard> {
  static const _total = AppConfig.requestAcceptSeconds;
  late int _left = _total;
  Timer? _timer;
  bool _accepting = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_left <= 1) {
        t.cancel();
        widget.onTimeout();
      } else {
        setState(() => _left--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _accept() {
    _timer?.cancel();
    setState(() => _accepting = true);
    widget.onAccept();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.request;
    final urgent = _left <= 15;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: r.isRedFlag ? AppColors.emergency : AppColors.primary, width: 1.6),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: .12), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(name: r.patientName, url: r.patientPhotoUrl, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.patientName, style: Theme.of(context).textTheme.titleMedium),
                    Text('${r.patientAge} yrs · ${r.patientSex}', style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ),
              _CountdownRing(left: _left, total: _total, urgent: urgent),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (r.isRedFlag) const Pill('Red flag', icon: Icons.warning_rounded, color: AppColors.emergency, filled: true),
              for (final s in r.symptoms) Pill(s, color: AppColors.coral),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TRIAGE SUMMARY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.muted, letterSpacing: .6)),
                const SizedBox(height: 4),
                Text(r.triageSummary, style: const TextStyle(color: AppColors.ink, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(r.channel.icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(r.channel.label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink)),
              const Spacer(),
              Text(Fmt.money(r.fee), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _accepting ? null : () {
                    _timer?.cancel();
                    widget.onDecline();
                  },
                  child: const Text('Decline'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: LoadingButton(label: 'Accept', icon: Icons.check_rounded, loading: _accepting, onPressed: _accept),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CountdownRing extends StatelessWidget {
  const _CountdownRing({required this.left, required this.total, required this.urgent});
  final int left;
  final int total;
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    final color = urgent ? AppColors.emergency : AppColors.primary;
    return SizedBox(
      width: 54,
      height: 54,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: left / total),
              duration: const Duration(milliseconds: 900),
              builder: (_, v, _) => CircularProgressIndicator(
                value: v,
                strokeWidth: 5,
                color: color,
                backgroundColor: color.withValues(alpha: .12),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$left', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: color)),
              Text('sec', style: TextStyle(fontSize: 9, color: color)),
            ],
          ),
        ],
      ),
    );
  }
}
