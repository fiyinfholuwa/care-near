import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../app/session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  bool _loading = false;
  String? _error;
  int _resendIn = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _code.addListener(() {
      setState(() {});
      if (_code.text.length == 6) _verify();
    });
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _resendIn = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_resendIn <= 1) t.cancel();
      if (mounted) setState(() => _resendIn--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Router redirects on success.
      await context.read<SessionController>().verifyOtp(_code.text);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
      _code.clear();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionController>();
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('Enter the code', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('We sent a 6-digit code by SMS to ${session.pendingPhone ?? 'your phone'}.'),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: () => _focus.requestFocus(),
            child: Stack(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (i) {
                    final filled = i < _code.text.length;
                    final active = i == _code.text.length;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 48,
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _error != null
                              ? AppColors.emergency
                              : active
                                  ? AppColors.primary
                                  : AppColors.border,
                          width: active ? 2 : 1,
                        ),
                      ),
                      child: Text(filled ? _code.text[i] : '',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                    );
                  }),
                ),
                Opacity(
                  opacity: 0,
                  child: TextField(
                    controller: _code,
                    focusNode: _focus,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppColors.emergency, fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 24),
          LoadingButton(label: 'Verify', loading: _loading, onPressed: _code.text.length == 6 ? _verify : null),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: _resendIn > 0
                  ? null
                  : () async {
                      await session.requestOtp(session.pendingPhone ?? '', session.pendingRole);
                      _startTimer();
                      if (context.mounted) showSnack(context, 'A new code is on its way.');
                    },
              child: Text(_resendIn > 0 ? 'Resend code in ${_resendIn}s' : 'Resend code'),
            ),
          ),
        ],
      ),
    );
  }
}
