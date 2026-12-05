import 'dart:async';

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

/// TM-6 / PT-S1: queue position and estimated wait until a doctor connects.
class WaitingRoomScreen extends StatefulWidget {
  const WaitingRoomScreen({super.key, required this.draft});
  final ConsultDraft draft;

  @override
  State<WaitingRoomScreen> createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends State<WaitingRoomScreen> with SingleTickerProviderStateMixin {
  StreamSubscription<QueueStatus>? _sub;
  QueueStatus? _status;
  int _eta = 0;
  Timer? _ticker;
  late final _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();

  @override
  void initState() {
    super.initState();
    _sub = context
        .read<AppDependencies>()
        .consultations
        .requestInstant(triage: widget.draft.triage, channel: widget.draft.channel, paymentReference: widget.draft.paymentReference!)
        .listen(_onStatus, onError: (Object e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    });
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _eta > 0) setState(() => _eta--);
    });
  }

  void _onStatus(QueueStatus s) {
    if (!mounted) return;
    setState(() {
      _status = s;
      if (s.phase == QueuePhase.waiting) _eta = s.estimatedWaitSeconds;
    });
    if (s.phase == QueuePhase.connected && s.consultationId != null) {
      context.pushReplacement(Routes.room(s.consultationId!));
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _ticker?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _cancel() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Leave the queue?'),
        content: const Text('Your payment will be returned to your CareNear wallet.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Stay')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Leave')),
        ],
      ),
    );
    if (ok == true && mounted) {
      showSnack(context, 'Fee credited to your wallet');
      context.go(Routes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _status;
    final matched = s != null && s.phase != QueuePhase.waiting && s.doctor != null;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.heroGradient),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(children: [
                    IconButton(onPressed: _cancel, icon: const Icon(Icons.close_rounded, color: Colors.white)),
                    const Spacer(),
                    Pill('Paid · ${Fmt.money(widget.draft.fee)}', filled: true, color: Colors.white24, icon: Icons.lock_rounded),
                  ]),
                  const Spacer(),
                  SizedBox(
                    width: 220,
                    height: 220,
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (_, _) => Stack(
                        alignment: Alignment.center,
                        children: [
                          for (final o in [0.0, .33, .66])
                            Opacity(
                              opacity: (1 - ((_pulse.value + o) % 1)).clamp(0, 1) * .35,
                              child: Container(
                                width: 110 + 110 * ((_pulse.value + o) % 1),
                                height: 110 + 110 * ((_pulse.value + o) % 1),
                                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              ),
                            ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 400),
                            child: matched
                                ? Avatar(key: const ValueKey('doc'), name: s.doctor!.name, url: s.doctor!.photoUrl, size: 120)
                                : Container(
                                    key: const ValueKey('q'),
                                    width: 120,
                                    height: 120,
                                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                    alignment: Alignment.center,
                                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                                      Text(s == null ? '…' : '#${s.position}',
                                          style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: AppColors.primary)),
                                      const Text('in queue', style: TextStyle(fontSize: 12, color: AppColors.inkSoft)),
                                    ]),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    matched ? '${s.doctor!.name} is joining' : 'Finding the next available doctor',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    matched
                        ? '${s.doctor!.specialty} · ${s.doctor!.rating} ★ · Opening your ${widget.draft.channel.label.toLowerCase()}…'
                        : s == null
                            ? 'Sending your request…'
                            : 'Estimated wait ${Fmt.duration(_eta)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(16)),
                    child: const Row(children: [
                      Icon(Icons.tips_and_updates_rounded, color: Colors.white),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Keep the app open. Find a quiet spot with good light, and have any medicines you are taking nearby.',
                          style: TextStyle(color: Colors.white, fontSize: 13, height: 1.35),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => context.push(Routes.emergency),
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    child: const Text('Feeling worse? Get emergency help'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
