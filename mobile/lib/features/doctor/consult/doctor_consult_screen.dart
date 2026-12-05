import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import 'consult_panels.dart';

/// Consultation workspace: call area on top, patient context / notes / chat below.
class DoctorConsultScreen extends StatefulWidget {
  const DoctorConsultScreen({super.key, required this.consultationId, this.request});
  final String consultationId;
  final ConsultRequest? request;

  @override
  State<DoctorConsultScreen> createState() => _DoctorConsultScreenState();
}

class _DoctorConsultScreenState extends State<DoctorConsultScreen> {
  late final Future<PatientChart> _chart =
      context.read<AppDependencies>().practice.chartForConsultation(widget.consultationId);

  final _notes = SoapControllers();
  Timer? _timer;
  int _seconds = 0;
  bool _muted = false;
  bool _cameraOff = false;
  bool _escalated = false;

  ConsultChannel get _channel => widget.request?.channel ?? ConsultChannel.video;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => _seconds++));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _notes.dispose();
    super.dispose();
  }

  Future<bool> _confirm(String title, String body, String action, {Color? color}) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
            FilledButton(
              style: color == null ? null : FilledButton.styleFrom(backgroundColor: color),
              onPressed: () => Navigator.pop(c, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _redFlag() async {
    final ok = await _confirm(
      'Mark as red flag?',
      'The patient will immediately see emergency guidance and the nearest emergency-capable facility with directions and a call button.',
      'Send emergency info',
      color: AppColors.emergency,
    );
    if (!ok || !mounted) return;
    try {
      await context.read<AppDependencies>().practice.escalateRedFlag(widget.consultationId);
      if (!mounted) return;
      setState(() => _escalated = true);
      showSnack(context, 'Nearest emergency facility sent to patient');
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    }
  }

  Future<void> _end() async {
    final ok = await _confirm(
      'End consultation?',
      'Make sure your notes are complete. The patient gets a summary and a ${AppConfig.followUpWindowHours}h free follow-up window.',
      'End consult',
    );
    if (!ok || !mounted) return;
    _timer?.cancel();
    context.go(Routes.drHome);
    showSnack(context, 'Consult completed · ${Fmt.duration(_seconds)}');
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.request?.patientName ?? 'Patient';
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _end();
      },
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: _end),
            title: Text(name),
            actions: [
              IconButton(
                tooltip: 'Red flag',
                onPressed: _escalated ? null : _redFlag,
                icon: Icon(Icons.emergency_share_rounded, color: _escalated ? AppColors.muted : AppColors.emergency),
              ),
            ],
          ),
          body: Column(
            children: [
              _CallArea(
                name: name,
                photo: widget.request?.patientPhotoUrl,
                channel: _channel,
                seconds: _seconds,
                muted: _muted,
                cameraOff: _cameraOff,
                onMute: () => setState(() => _muted = !_muted),
                onCamera: () => setState(() => _cameraOff = !_cameraOff),
                onEnd: _end,
              ),
              if (_escalated)
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: InfoBanner(
                    icon: Icons.emergency_rounded,
                    color: AppColors.emergency,
                    text: 'Red flag raised. Emergency guidance and nearest facility were sent to the patient.',
                  ),
                ),
              const TabBar(
                tabs: [Tab(text: 'Patient'), Tab(text: 'Notes'), Tab(text: 'Chat')],
                labelStyle: TextStyle(fontWeight: FontWeight.w700),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    FutureBuilder<PatientChart>(
                      future: _chart,
                      builder: (_, s) => s.hasData
                          ? PatientChartPanel(chart: s.data!, request: widget.request)
                          : s.hasError
                              ? EmptyState(icon: Icons.error_outline, title: 'Could not load chart', message: '${s.error}')
                              : const SkeletonList(count: 3),
                    ),
                    SoapNotesPanel(controllers: _notes),
                    ConsultChatPanel(patientName: name, opening: widget.request?.triageSummary),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: FilledButton.icon(
              onPressed: () => context.push(Routes.drPrescribe(widget.consultationId)),
              icon: const Icon(Icons.edit_note_rounded),
              label: const Text('Write prescription'),
            ),
          ),
        ),
      ),
    );
  }
}

class _CallArea extends StatelessWidget {
  const _CallArea({
    required this.name,
    required this.photo,
    required this.channel,
    required this.seconds,
    required this.muted,
    required this.cameraOff,
    required this.onMute,
    required this.onCamera,
    required this.onEnd,
  });

  final String name;
  final String? photo;
  final ConsultChannel channel;
  final int seconds;
  final bool muted;
  final bool cameraOff;
  final VoidCallback onMute;
  final VoidCallback onCamera;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final isVideo = channel == ConsultChannel.video;
    return Container(
      height: 230,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(22)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (isVideo && photo != null)
            Opacity(opacity: .9, child: AppImage(photo, fit: BoxFit.cover))
          else
            Center(child: Avatar(name: name, url: photo, size: 92)),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black45, Colors.transparent, Colors.black54],
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Pill('${channel.label} · ${Fmt.duration(seconds)}', icon: channel.icon, color: Colors.white),
          ),
          const Positioned(top: 12, right: 12, child: _NetworkBars(bars: 4)),
          if (isVideo)
            Positioned(
              right: 12,
              bottom: 64,
              child: Container(
                width: 64,
                height: 86,
                decoration: BoxDecoration(
                  color: AppColors.primaryDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white24),
                ),
                child: Icon(cameraOff ? Icons.videocam_off_rounded : Icons.person_rounded, color: Colors.white54),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _RoundBtn(icon: muted ? Icons.mic_off_rounded : Icons.mic_rounded, onTap: onMute, active: muted),
                if (isVideo) ...[
                  const SizedBox(width: 14),
                  _RoundBtn(icon: cameraOff ? Icons.videocam_off_rounded : Icons.videocam_rounded, onTap: onCamera, active: cameraOff),
                  const SizedBox(width: 14),
                  _RoundBtn(icon: Icons.screen_share_rounded, onTap: () => showSnack(context, 'Screen sharing started')),
                ],
                const SizedBox(width: 14),
                _RoundBtn(icon: Icons.call_end_rounded, onTap: onEnd, color: AppColors.emergency),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  const _RoundBtn({required this.icon, required this.onTap, this.active = false, this.color});
  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  final Color? color;

  @override
  Widget build(BuildContext context) => Material(
        color: color ?? (active ? Colors.white : Colors.white24),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(icon, color: active && color == null ? AppColors.ink : Colors.white, size: 22),
          ),
        ),
      );
}

class _NetworkBars extends StatelessWidget {
  const _NetworkBars({required this.bars});
  final int bars;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(10)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 1; i <= 4; i++)
              Container(
                width: 4,
                height: 4.0 + i * 3,
                margin: const EdgeInsets.only(left: 2),
                decoration: BoxDecoration(
                  color: i <= bars ? AppColors.accent : Colors.white30,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ],
        ),
      );
}
