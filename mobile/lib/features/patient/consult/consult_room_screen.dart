import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/call_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../di/app_dependencies.dart';
import 'widgets/chat_panel.dart';

enum _Mode { video, audio, chat }

/// TM-2/3/4/5, PT-S2: chat, audio and video in one room. Video drops to audio
/// below 300 kbps; a dropped call gets a 30-second reconnect window and then
/// moves to chat with the fee credited per policy.
class ConsultRoomScreen extends StatefulWidget {
  const ConsultRoomScreen({super.key, required this.consultationId});
  final String consultationId;

  @override
  State<ConsultRoomScreen> createState() => _ConsultRoomScreenState();
}

class _ConsultRoomScreenState extends State<ConsultRoomScreen> {
  Consultation? _consult;
  _Mode _mode = _Mode.video;
  CallQuality _quality = const CallQuality(kbps: 1200, packetLoss: 0, connected: true);
  StreamSubscription<CallQuality>? _qSub;
  Timer? _clock;
  int _elapsed = 0;
  bool _muted = false, _camOff = false, _frontCam = true;
  int? _reconnectLeft;
  Timer? _reconnectTimer;
  String? _notice;
  bool _ending = false;

  CallService get _calls => context.read<AppDependencies>().calls;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final deps = context.read<AppDependencies>();
    final c = await deps.consultations.getById(widget.consultationId);
    if (!mounted) return;
    setState(() {
      _consult = c;
      _mode = switch (c.channel) {
        ConsultChannel.video => _Mode.video,
        ConsultChannel.audio => _Mode.audio,
        ConsultChannel.chat => _Mode.chat,
      };
    });
    if (_mode != _Mode.chat) {
      _qSub = _calls.quality.listen(_onQuality);
      await _calls.join(c.id, video: _mode == _Mode.video);
    }
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _reconnectLeft == null) setState(() => _elapsed++);
    });
  }

  void _onQuality(CallQuality q) {
    if (!mounted) return;
    setState(() => _quality = q);
    if (!q.connected) {
      _startReconnect();
    } else {
      if (_reconnectLeft != null) {
        _reconnectTimer?.cancel();
        setState(() {
          _reconnectLeft = null;
          _notice = 'Reconnected';
        });
      }
      if (_mode == _Mode.video && !q.supportsVideo) {
        setState(() {
          _mode = _Mode.audio;
          _notice = 'Weak connection – switched to audio to keep your consult going';
        });
      }
    }
  }

  void _startReconnect() {
    if (_reconnectLeft != null) return;
    setState(() => _reconnectLeft = AppConfig.reconnectWindowSeconds);
    _reconnectTimer = Timer.periodic(const Duration(seconds: 1), (t) async {
      if (!mounted) return t.cancel();
      if (_reconnectLeft! <= 1) {
        t.cancel();
        await _moveToChat();
      } else {
        setState(() => _reconnectLeft = _reconnectLeft! - 1);
      }
    });
  }

  Future<void> _moveToChat() async {
    await _calls.leave();
    if (!mounted) return;
    final c = await context.read<AppDependencies>().consultations.markInterrupted(widget.consultationId, movedToChat: true);
    if (!mounted) return;
    setState(() {
      _consult = c;
      _reconnectLeft = null;
      _mode = _Mode.chat;
      _notice = 'The call could not reconnect, so we moved your consult to chat. The call portion has been credited to your wallet.';
    });
  }

  Future<void> _end() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('End consultation?'),
        content: const Text('You can still message your doctor for free for 72 hours.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep talking')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('End')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _ending = true);
    await _calls.leave();
    if (!mounted) return;
    await context.read<AppDependencies>().consultations.complete(widget.consultationId);
    if (mounted) context.pushReplacement(Routes.summary(widget.consultationId));
  }

  void _openNetworkSim() => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (c) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text('Simulate network (demo)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
            ),
            for (final (label, q) in [
              ('Strong 4G · 1.2 Mbps', const CallQuality(kbps: 1200, packetLoss: .01, connected: true)),
              ('Weak 3G · 220 kbps (video → audio)', const CallQuality(kbps: 220, packetLoss: .06, connected: true)),
              ('Very weak · 60 kbps', const CallQuality(kbps: 60, packetLoss: .12, connected: true)),
              ('Call drops', const CallQuality(kbps: 0, packetLoss: 1, connected: false)),
            ])
              ListTile(
                leading: Icon(q.connected ? Icons.signal_cellular_alt_rounded : Icons.signal_cellular_off_rounded),
                title: Text(label),
                onTap: () {
                  Navigator.pop(c);
                  _calls.simulate(q);
                },
              ),
          ]),
        ),
      );

  @override
  void dispose() {
    _qSub?.cancel();
    _clock?.cancel();
    _reconnectTimer?.cancel();
    _calls.leave();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _consult;
    if (c == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final isCall = _mode != _Mode.chat;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _end();
      },
      child: Scaffold(
        backgroundColor: isCall ? AppColors.ink : AppColors.background,
        appBar: AppBar(
          backgroundColor: isCall ? AppColors.ink : AppColors.background,
          foregroundColor: isCall ? Colors.white : AppColors.ink,
          titleSpacing: 0,
          leading: IconButton(icon: const Icon(Icons.keyboard_arrow_down_rounded), onPressed: _end),
          title: Row(children: [
            Avatar(name: c.doctor.name, url: c.doctor.photoUrl, size: 36, online: true),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.doctor.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: isCall ? Colors.white : AppColors.ink)),
                Text(isCall ? Fmt.duration(_elapsed) : 'Online · replies in minutes',
                    style: TextStyle(fontSize: 12, color: isCall ? Colors.white60 : AppColors.inkSoft)),
              ]),
            ),
          ]),
          actions: [
            if (isCall) _Bars(quality: _quality, onTap: _openNetworkSim),
            IconButton(
              tooltip: isCall ? 'Open chat' : 'Back to call',
              onPressed: c.channel == ConsultChannel.chat && !isCall
                  ? null
                  : () => setState(() => _mode = isCall ? _Mode.chat : (_quality.supportsVideo ? _Mode.video : _Mode.audio)),
              icon: Icon(isCall ? Icons.chat_bubble_outline_rounded : Icons.call_rounded),
            ),
          ],
        ),
        body: Column(
          children: [
            if (_notice != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                child: InfoBanner(
                  text: _notice!,
                  icon: Icons.network_check_rounded,
                  color: AppColors.amber,
                  action: IconButton(icon: const Icon(Icons.close_rounded, size: 18), onPressed: () => setState(() => _notice = null)),
                ),
              ),
            Expanded(
              child: switch (_mode) {
                _Mode.chat => ChatPanel(consultationId: c.id, doctor: c.doctor),
                _ => _CallStage(
                    doctor: c.doctor,
                    video: _mode == _Mode.video,
                    camOff: _camOff,
                    frontCam: _frontCam,
                    reconnectLeft: _reconnectLeft,
                    onRetry: () => _calls.simulate(const CallQuality(kbps: 900, packetLoss: .02, connected: true)),
                  ),
              },
            ),
            if (isCall)
              _Controls(
                muted: _muted,
                camOff: _camOff,
                video: _mode == _Mode.video,
                ending: _ending,
                onMute: () => setState(() => _muted = !_muted),
                onCam: () => setState(() => _camOff = !_camOff),
                onFlip: () => setState(() => _frontCam = !_frontCam),
                onEnd: _end,
              )
            else
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  child: TextButton.icon(
                    onPressed: _ending ? null : _end,
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: const Text('End consultation'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars({required this.quality, required this.onTap});
  final CallQuality quality;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (var i = 1; i <= 4; i++)
              Container(
                margin: const EdgeInsets.only(right: 2),
                width: 4,
                height: 4.0 + i * 3,
                decoration: BoxDecoration(
                  color: i <= quality.bars
                      ? (quality.bars >= 3 ? AppColors.success : quality.bars == 2 ? AppColors.amber : AppColors.emergency)
                      : Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ]),
        ),
      );
}

class _CallStage extends StatelessWidget {
  const _CallStage({
    required this.doctor,
    required this.video,
    required this.camOff,
    required this.frontCam,
    required this.reconnectLeft,
    required this.onRetry,
  });

  final Doctor doctor;
  final bool video;
  final bool camOff;
  final bool frontCam;
  final int? reconnectLeft;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          if (video)
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: AppImage(doctor.photoUrl, radius: 24)),
            )
          else
            Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Avatar(name: doctor.name, url: doctor.photoUrl, size: 140),
              const SizedBox(height: 18),
              const Text('Audio call', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text('Uses about 0.5 MB per minute', style: TextStyle(color: Colors.white54)),
            ]),
          if (video)
            Positioned(
              right: 20,
              top: 12,
              child: Container(
                width: 96,
                height: 136,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white24, width: 2),
                ),
                child: Center(
                  child: Icon(camOff ? Icons.videocam_off_rounded : (frontCam ? Icons.person_rounded : Icons.landscape_rounded),
                      color: Colors.white54, size: 36),
                ),
              ),
            ),
          if (reconnectLeft != null)
            Container(
              color: Colors.black.withValues(alpha: .7),
              alignment: Alignment.center,
              padding: const EdgeInsets.all(32),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                SizedBox(
                  width: 84,
                  height: 84,
                  child: Stack(alignment: Alignment.center, children: [
                    CircularProgressIndicator(
                      value: reconnectLeft! / AppConfig.reconnectWindowSeconds,
                      strokeWidth: 5,
                      color: AppColors.amber,
                      backgroundColor: Colors.white12,
                    ),
                    Text('$reconnectLeft', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
                  ]),
                ),
                const SizedBox(height: 18),
                const Text('Connection lost – reconnecting…',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                const Text(
                  "If we can't reconnect, your consult moves to chat and the call fee is credited. It will not be marked complete.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white38), minimumSize: const Size(160, 46)),
                  onPressed: onRetry,
                  child: const Text('Retry now'),
                ),
              ]),
            ),
        ],
      );
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.muted,
    required this.camOff,
    required this.video,
    required this.ending,
    required this.onMute,
    required this.onCam,
    required this.onFlip,
    required this.onEnd,
  });

  final bool muted, camOff, video, ending;
  final VoidCallback onMute, onCam, onFlip, onEnd;

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _RoundButton(icon: muted ? Icons.mic_off_rounded : Icons.mic_rounded, active: muted, onTap: onMute, label: 'Mute'),
              if (video) _RoundButton(icon: camOff ? Icons.videocam_off_rounded : Icons.videocam_rounded, active: camOff, onTap: onCam, label: 'Camera'),
              if (video) _RoundButton(icon: Icons.cameraswitch_rounded, onTap: onFlip, label: 'Flip'),
              _RoundButton(icon: Icons.call_end_rounded, onTap: ending ? null : onEnd, color: AppColors.emergency, label: 'End'),
            ],
          ),
        ),
      );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap, required this.label, this.active = false, this.color});
  final IconData icon;
  final VoidCallback? onTap;
  final String label;
  final bool active;
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
        Material(
          color: color ?? (active ? Colors.white : Colors.white12),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Icon(icon, color: color != null ? Colors.white : (active ? AppColors.ink : Colors.white), size: 26),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
      ]);
}
