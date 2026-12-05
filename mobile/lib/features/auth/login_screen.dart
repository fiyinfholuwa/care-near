import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/router.dart';
import '../../app/session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models/models.dart';
import '../../di/app_dependencies.dart';
import 'widgets/brand_mark.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  UserRole _role = UserRole.patient;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await context.read<SessionController>().requestOtp('+234${_phone.text.trim()}', _role);
      if (mounted) context.push(Routes.otp);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _demo(UserRole role) async {
    setState(() => _loading = true);
    try {
      await context.read<SessionController>().demoSignIn(role);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDemo = context.read<AppDependencies>().isDemo;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          children: [
            const Row(
              children: [
                BrandMark(size: 42),
                SizedBox(width: 10),
                Text('CareNear', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.ink)),
              ],
            ),
            const SizedBox(height: 36),
            Text('Welcome', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            const Text('Sign in or create an account with your phone number.'),
            const SizedBox(height: 26),
            _RoleSwitch(role: _role, onChanged: (r) => setState(() => _role = r)),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Padding(
                key: ValueKey(_role),
                padding: const EdgeInsets.only(top: 10, bottom: 14),
                child: Text(
                  switch (_role) {
                    UserRole.patient => 'Find care near you and talk to a doctor in minutes.',
                    UserRole.doctor => 'See patients on your schedule. Licence checked before your first consult.',
                    UserRole.facility => 'Pharmacies, hospitals, clinics and labs: list your facility for free or claim an existing listing.',
                  },
                  style: const TextStyle(fontSize: 13, color: AppColors.inkSoft),
                ),
              ),
            ),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumberNational],
              decoration: InputDecoration(
                labelText: 'Phone number',
                hintText: '803 123 4567',
                errorText: _error,
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(left: 14, right: 8),
                  child: Text('🇳🇬 +234', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
              ),
              onSubmitted: (_) => _continue(),
            ),
            const SizedBox(height: 16),
            LoadingButton(label: 'Continue', loading: _loading, onPressed: _continue),
            const SizedBox(height: 16),
            Row(children: const [
              Expanded(child: Divider()),
              Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('or')),
              Expanded(child: Divider()),
            ]),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => showSnack(context, 'Google sign-in connects when the backend is live.'),
              icon: const Icon(Icons.g_mobiledata_rounded, size: 30),
              label: const Text('Continue with Google'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => showSnack(context, 'Apple sign-in connects when the backend is live.'),
              icon: const Icon(Icons.apple_rounded),
              label: const Text('Continue with Apple'),
            ),
            if (isDemo) ...[
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.amberSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(children: [
                      Icon(Icons.science_rounded, color: AppColors.amber, size: 18),
                      SizedBox(width: 6),
                      Text('Demo mode', style: TextStyle(fontWeight: FontWeight.w800)),
                    ]),
                    const SizedBox(height: 4),
                    const Text('OTP code is 123456. Numbers ending in 0 sign up as a new user (try it as a Facility to see onboarding). Or jump straight in:',
                        style: TextStyle(fontSize: 13)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final (role, label) in [
                          (UserRole.patient, 'Patient'),
                          (UserRole.doctor, 'Doctor'),
                          (UserRole.facility, 'Facility'),
                        ]) ...[
                          if (role != UserRole.patient) const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton.tonal(
                              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46), padding: EdgeInsets.zero),
                              onPressed: _loading ? null : () => _demo(role),
                              child: Text(label),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            const Text(
              'By continuing you agree to our Terms, Privacy Policy and Telemedicine Consent. '
              'CareNear does not replace emergency services.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleSwitch extends StatelessWidget {
  const _RoleSwitch({required this.role, required this.onChanged});
  final UserRole role;
  final ValueChanged<UserRole> onChanged;

  @override
  Widget build(BuildContext context) => SegmentedButton<UserRole>(
        segments: const [
          ButtonSegment(value: UserRole.patient, icon: Icon(Icons.person_rounded), label: Text('Patient')),
          ButtonSegment(value: UserRole.doctor, icon: Icon(Icons.medical_services_rounded), label: Text('Doctor')),
          ButtonSegment(value: UserRole.facility, icon: Icon(Icons.storefront_rounded), label: Text('Facility')),
        ],
        selected: {role},
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: AppColors.mint,
          selectedForegroundColor: AppColors.primaryDark,
          minimumSize: const Size.fromHeight(48),
        ),
        onSelectionChanged: (s) => onChanged(s.first),
      );
}
