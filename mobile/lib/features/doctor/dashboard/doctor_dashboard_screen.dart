import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../app/session_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import 'incoming_request_card.dart';

class DoctorDashboardScreen extends StatefulWidget {
  const DoctorDashboardScreen({super.key});

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  DoctorPracticeProfile? _profile;
  EarningsSummary? _earnings;
  List<Appointment> _today = const [];
  bool _toggling = false;
  String? _error;

  StreamSubscription<ConsultRequest>? _sub;
  final List<ConsultRequest> _requests = [];

  AppDependencies get _deps => context.read<AppDependencies>();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final practice = _deps.practice;
      final results = await Future.wait([
        practice.profile(),
        practice.earnings(),
        practice.schedule(DateTime.now()),
      ]);
      if (!mounted) return;
      setState(() {
        _profile = results[0] as DoctorPracticeProfile;
        _earnings = results[1] as EarningsSummary;
        _today = results[2] as List<Appointment>;
      });
      if (_profile!.isOnline) _listen();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  void _listen() {
    _sub?.cancel();
    _sub = _deps.practice.incomingRequests().listen((r) {
      if (!mounted) return;
      setState(() => _requests.add(r));
    });
  }

  Future<void> _toggleOnline(bool online) async {
    setState(() => _toggling = true);
    try {
      final p = await _deps.practice.setOnline(online);
      if (!mounted) return;
      setState(() => _profile = p);
      if (online) {
        _listen();
        showSnack(context, "You're online. Instant requests will appear here.");
      } else {
        await _sub?.cancel();
        _sub = null;
        if (mounted) setState(_requests.clear);
      }
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _toggling = false);
    }
  }

  Future<void> _accept(ConsultRequest r) async {
    try {
      final consultId = await _deps.practice.accept(r.id);
      if (!mounted) return;
      setState(() => _requests.remove(r));
      context.push(Routes.drConsult(consultId), extra: r);
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    }
  }

  Future<void> _dismiss(ConsultRequest r, {required bool timedOut}) async {
    setState(() => _requests.remove(r));
    if (!timedOut) unawaited(_deps.practice.decline(r.id));
    showSnack(context, timedOut ? 'No response in 60s – reassigned to another doctor' : 'Reassigned to another doctor');
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionController>().user;
    final p = _profile;

    return Scaffold(
      body: SafeArea(
        child: _error != null
            ? EmptyState(
                icon: Icons.wifi_off_rounded,
                title: 'Could not load your dashboard',
                message: _error,
                action: FilledButton.tonal(onPressed: _load, child: const Text('Try again')),
              )
            : p == null
                ? const SkeletonList(count: 5, height: 110)
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                      children: [
                        _Header(name: user?.firstName ?? p.doctor.name, photo: p.doctor.photoUrl),
                        const SizedBox(height: 16),
                        _OnlineCard(profile: p, busy: _toggling, onChanged: _toggleOnline),
                        if (_requests.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          SectionHeader('Incoming requests (${_requests.length})'),
                          for (final r in _requests)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: IncomingRequestCard(
                                key: ValueKey(r.id),
                                request: r,
                                onAccept: () => _accept(r),
                                onDecline: () => _dismiss(r, timedOut: false),
                                onTimeout: () => _dismiss(r, timedOut: true),
                              ),
                            ),
                        ] else if (p.isOnline) ...[
                          const SizedBox(height: 16),
                          const _WaitingForRequests(),
                        ],
                        const SizedBox(height: 20),
                        _Stats(profile: p, earnings: _earnings),
                        const SizedBox(height: 24),
                        SectionHeader('Today\'s schedule', action: 'See all', onAction: () => context.go(Routes.drSchedule)),
                        if (_today.isEmpty)
                          const AppCard(child: Text('No booked consults today. Go online to take instant requests.'))
                        else
                          for (final a in _today.take(3)) _ScheduleTile(a),
                      ],
                    ),
                  ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.photo});
  final String name;
  final String photo;

  String get _greeting {
    final h = DateTime.now().hour;
    return h < 12 ? 'Good morning' : h < 17 ? 'Good afternoon' : 'Good evening';
  }

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Avatar(name: name, url: photo, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_greeting, style: const TextStyle(color: AppColors.inkSoft, fontSize: 13)),
                Text('Dr. ${name.replaceAll('Dr. ', '')}', style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
          ),
          IconButton.filledTonal(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded)),
        ],
      );
}

class _OnlineCard extends StatelessWidget {
  const _OnlineCard({required this.profile, required this.busy, required this.onChanged});
  final DoctorPracticeProfile profile;
  final bool busy;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final online = profile.isOnline;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: online ? AppColors.heroGradient : null,
        color: online ? null : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: online ? null : Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(online ? Icons.wifi_tethering_rounded : Icons.wifi_tethering_off_rounded,
                  color: online ? Colors.white : AppColors.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(online ? 'You are online' : 'You are offline',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: online ? Colors.white : AppColors.ink)),
                    Text(
                      online ? 'Receiving instant consult requests' : 'Go online to receive instant requests',
                      style: TextStyle(fontSize: 13, color: online ? Colors.white70 : AppColors.inkSoft),
                    ),
                  ],
                ),
              ),
              if (busy)
                SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.4, color: online ? Colors.white : AppColors.primary))
              else
                Switch(
                  value: online,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.accent,
                  onChanged: profile.canGoOnline ? onChanged : null,
                ),
            ],
          ),
          if (!profile.canGoOnline) ...[
            const SizedBox(height: 12),
            const InfoBanner(
              icon: Icons.lock_clock_rounded,
              color: AppColors.amber,
              text: 'You can go online once verification and training are complete. Check progress in Profile.',
            ),
          ],
        ],
      ),
    );
  }
}

class _WaitingForRequests extends StatelessWidget {
  const _WaitingForRequests();

  @override
  Widget build(BuildContext context) => const AppCard(
        color: AppColors.mint,
        child: Row(
          children: [
            SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4)),
            SizedBox(width: 14),
            Expanded(
              child: Text('Waiting for instant requests… you have 60 seconds to accept each one.',
                  style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
}

class _Stats extends StatelessWidget {
  const _Stats({required this.profile, required this.earnings});
  final DoctorPracticeProfile profile;
  final EarningsSummary? earnings;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      (Icons.medical_services_rounded, '${profile.todayConsults}', 'Consults today', AppColors.primary),
      (Icons.bolt_rounded, '${(profile.acceptanceRate * 100).round()}%', 'Acceptance rate', AppColors.amber),
      (Icons.payments_rounded, Fmt.money(earnings?.todayNet ?? 0), 'Earned today', AppColors.success),
      (Icons.star_rounded, profile.doctor.rating.toStringAsFixed(1), '${profile.doctor.reviewCount} reviews', AppColors.coral),
    ];
    return GridView.count(
      padding: EdgeInsets.zero,
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        for (final t in tiles)
          AppCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(t.$1, color: t.$4, size: 22),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(child: Text(t.$2, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.ink))),
                    Text(t.$3, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ScheduleTile extends StatelessWidget {
  const _ScheduleTile(this.a);
  final Appointment a;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: AppCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(12)),
                child: Text(Fmt.time(a.start), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primaryDark, fontSize: 12)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.patientName ?? 'Patient', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
                    Text(a.reason ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5)),
                  ],
                ),
              ),
              Icon(a.channel.icon, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Pill(a.status.label, color: a.status.color, dense: true),
            ],
          ),
        ),
      );
}
