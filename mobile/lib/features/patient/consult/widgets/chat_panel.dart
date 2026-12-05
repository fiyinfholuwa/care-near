import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/models.dart';
import '../../../../di/app_dependencies.dart';

/// TM-2: real-time chat with typing indicator, read receipts and attachments.
class ChatPanel extends StatefulWidget {
  const ChatPanel({super.key, required this.consultationId, required this.doctor, this.readOnly = false});
  final String consultationId;
  final Doctor doctor;
  final bool readOnly;

  @override
  State<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends State<ChatPanel> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  StreamSubscription<List<ChatMessage>>? _sub;
  List<ChatMessage> _messages = [];
  bool _doctorTyping = false;

  @override
  void initState() {
    super.initState();
    _sub = context.read<AppDependencies>().consultations.messages(widget.consultationId).listen((m) {
      if (!mounted) return;
      final lastMine = m.isNotEmpty && m.last.senderId == 'me';
      setState(() {
        _messages = m;
        _doctorTyping = lastMine && m.last.isRead;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send([String? text, MessageKind kind = MessageKind.text]) {
    final t = (text ?? _text.text).trim();
    if (t.isEmpty) return;
    _text.clear();
    context.read<AppDependencies>().consultations.sendMessage(widget.consultationId, t, kind: kind);
  }

  void _attach() => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (c) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_rounded, color: AppColors.primary),
              title: const Text('Photo'),
              onTap: () {
                Navigator.pop(c);
                _send('📷 Photo: rash_on_arm.jpg', MessageKind.image);
              },
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.emergency),
              title: const Text('PDF / lab result'),
              onTap: () {
                Navigator.pop(c);
                _send('📄 Full_blood_count.pdf', MessageKind.file);
              },
            ),
            ListTile(
              leading: const Icon(Icons.mic_rounded, color: AppColors.info),
              title: const Text('Voice note'),
              onTap: () {
                Navigator.pop(c);
                _send('🎙️ Voice note · 0:14', MessageKind.file);
              },
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              itemCount: _messages.length + (_doctorTyping ? 1 : 0),
              itemBuilder: (_, i) {
                if (i == _messages.length) return const _Typing();
                return _Bubble(message: _messages[i]);
              },
            ),
          ),
          if (!widget.readOnly)
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.border))),
                child: Row(children: [
                  IconButton(onPressed: _attach, icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary)),
                  Expanded(
                    child: TextField(
                      controller: _text,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(hintText: 'Message your doctor', isDense: true),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filled(onPressed: _send, icon: const Icon(Icons.send_rounded)),
                ]),
              ),
            ),
        ],
      );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.kind == MessageKind.system) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(child: Pill(message.text, color: AppColors.inkSoft, dense: true)),
      );
    }
    final mine = message.senderId == 'me';
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .78),
        decoration: BoxDecoration(
          color: mine ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mine ? 18 : 4),
            bottomRight: Radius.circular(mine ? 4 : 18),
          ),
          border: mine ? null : Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(message.text, style: TextStyle(color: mine ? Colors.white : AppColors.ink, fontSize: 15, height: 1.35)),
            const SizedBox(height: 4),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Text(Fmt.time(message.sentAt), style: TextStyle(fontSize: 10.5, color: mine ? Colors.white70 : AppColors.muted)),
              if (mine) ...[
                const SizedBox(width: 4),
                Icon(message.isRead ? Icons.done_all_rounded : Icons.done_rounded, size: 14, color: message.isRead ? AppColors.mint : Colors.white70),
              ],
            ]),
          ],
        ),
      ),
    );
  }
}

class _Typing extends StatefulWidget {
  const _Typing();

  @override
  State<_Typing> createState() => _TypingState();
}

class _TypingState extends State<_Typing> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, _) => Row(mainAxisSize: MainAxisSize.min, children: [
              for (var i = 0; i < 3; i++)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: AppColors.muted.withValues(alpha: ((_c.value * 3 - i) % 3) < 1 ? 1 : .35),
                    shape: BoxShape.circle,
                  ),
                ),
            ]),
          ),
        ),
      );
}
