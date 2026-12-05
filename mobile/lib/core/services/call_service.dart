import 'dart:async';

/// Network quality samples emitted during a call (call_quality_sample event).
class CallQuality {
  const CallQuality({required this.kbps, required this.packetLoss, required this.connected});
  final int kbps;
  final double packetLoss;
  final bool connected;

  /// PT-S2 / TM-4 thresholds.
  bool get supportsVideo => connected && kbps >= 300;
  bool get supportsAudio => connected && kbps >= 50;

  int get bars => !connected ? 0 : kbps >= 800 ? 4 : kbps >= 300 ? 3 : kbps >= 100 ? 2 : 1;
}

/// Abstraction over the WebRTC provider (Twilio / Agora / Daily / LiveKit –
/// chosen after the network spike). The UI only consumes [quality].
abstract interface class CallService {
  Stream<CallQuality> get quality;
  Future<void> join(String consultationId, {required bool video});
  Future<void> leave();

  /// Demo hooks used by the "simulate network" sheet.
  void simulate(CallQuality q);
}

class MockCallService implements CallService {
  final _ctrl = StreamController<CallQuality>.broadcast();
  Timer? _timer;
  CallQuality _current = const CallQuality(kbps: 1200, packetLoss: 0.01, connected: true);

  @override
  Stream<CallQuality> get quality => _ctrl.stream;

  @override
  Future<void> join(String consultationId, {required bool video}) async {
    await Future.delayed(const Duration(milliseconds: 600));
    _ctrl.add(_current);
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => _ctrl.add(_current));
  }

  @override
  Future<void> leave() async {
    _timer?.cancel();
  }

  @override
  void simulate(CallQuality q) {
    _current = q;
    _ctrl.add(q);
  }
}
