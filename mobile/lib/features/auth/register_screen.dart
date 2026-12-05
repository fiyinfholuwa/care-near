import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models/models.dart';

/// PRD §8.1 onboarding: name, date of birth, sex, consents. Doctors also give
/// specialty and licence number (§9.1) and then wait for verification.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _licence = TextEditingController();
  DateTime? _dob;
  String _sex = 'Female';
  String _specialty = 'General Practice';
  String _repRole = 'Owner';
  bool _terms = false, _privacy = false, _tele = false;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _licence.dispose();
    super.dispose();
  }

  bool get _consented => _terms && _privacy && _tele;

  Future<void> _pickDob() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(1995),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _dob = d);
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final session = context.read<SessionController>();
    final isFacility = session.pendingRole == UserRole.facility;
    if (_dob == null && !isFacility) {
      return showSnack(context, 'Add your date of birth.', error: true);
    }
    if (!_consented) {
      return showSnack(context, 'Please accept all three consents to continue.', error: true);
    }
    setState(() => _loading = true);
    try {
      await session.completeRegistration(
        RegistrationData(
          name: _name.text.trim(),
          dateOfBirth: _dob ?? DateTime(1990),
          sex: isFacility ? _repRole : _sex,
          role: session.pendingRole,
          email: _email.text.trim().isEmpty ? null : _email.text.trim(),
          acceptedTerms: _terms,
          acceptedPrivacy: _privacy,
          acceptedTelemedicine: _tele,
          specialty: session.pendingRole == UserRole.doctor ? _specialty : null,
          licenceNumber: session.pendingRole == UserRole.doctor
              ? _licence.text.trim()
              : null,
        ),
      );
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = context.read<SessionController>().pendingRole;
    final isDoctor = role == UserRole.doctor;
    final isFacility = role == UserRole.facility;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create your account'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.read<SessionController>().logout(),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text(switch (role) {
              UserRole.doctor => 'Tell us about your practice',
              UserRole.facility => 'First, tell us about you. You will add your facility details next.',
              UserRole.patient =>
                'A few details so doctors can help you safely.',
            }),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: (v) => (v == null || v.trim().split(' ').length < 2)
                  ? 'Enter your first and last name'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email (optional)'),
            ),
            if (isFacility) ...[
              const SizedBox(height: 14),
              const Text(
                'Your role at the facility',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final r in [
                    'Owner',
                    'Manager',
                    'Superintendent pharmacist',
                    'Medical director',
                  ])
                    ChoiceChip(
                      label: Text(r),
                      selected: _repRole == r,
                      onSelected: (_) => setState(() => _repRole = r),
                    ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 14),
              InkWell(
                onTap: _pickDob,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date of birth',
                    suffixIcon: Icon(Icons.calendar_today_rounded),
                  ),
                  child: Text(_dob == null ? 'Select' : Fmt.dateLong(_dob!)),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Sex',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final s in ['Female', 'Male', 'Prefer not to say'])
                    ChoiceChip(
                      label: Text(s),
                      selected: _sex == s,
                      onSelected: (_) => setState(() => _sex = s),
                    ),
                ],
              ),
            ],
            if (isDoctor) ...[
              const SizedBox(height: 18),
              DropdownButtonFormField<String>(
                initialValue: _specialty,
                decoration: const InputDecoration(labelText: 'Specialty'),
                items:
                    const [
                          'General Practice',
                          'Paediatrics',
                          'Obstetrics & Gynaecology',
                          'Cardiology',
                          'Dermatology',
                          'Mental Health',
                          'Ophthalmology',
                        ]
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                onChanged: (v) => setState(() => _specialty = v!),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _licence,
                decoration: const InputDecoration(
                  labelText: 'MDCN licence number',
                  hintText: 'MDCN/R/00000',
                ),
                validator: (v) => isDoctor && (v == null || v.trim().length < 6)
                    ? 'Enter your licence number'
                    : null,
              ),
              const SizedBox(height: 12),
              const InfoBanner(
                icon: Icons.verified_user_rounded,
                color: AppColors.primary,
                text: 'We verify every licence before your first consult. You can upload certificates, ID and bank details next – usually approved within 5 working days.',
              ),
            ],
            const SizedBox(height: 22),
            const Text(
              'Consent',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            _ConsentTile(
              value: _terms,
              onChanged: (v) => setState(() => _terms = v),
              text: 'I agree to the Terms of Service',
            ),
            _ConsentTile(
              value: _privacy,
              onChanged: (v) => setState(() => _privacy = v),
              text: 'I have read the Privacy Policy (NDPA 2023)',
            ),
            _ConsentTile(
              value: _tele,
              onChanged: (v) => setState(() => _tele = v),
              text: isFacility
                  ? 'I am authorised to represent this facility and will keep its information accurate'
                  : 'I consent to remote consultations and understand CareNear does not replace emergency care',
            ),
            const SizedBox(height: 16),
            LoadingButton(
              label: 'Create account',
              loading: _loading,
              onPressed: _consented ? _submit : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _ConsentTile extends StatelessWidget {
  const _ConsentTile({
    required this.value,
    required this.onChanged,
    required this.text,
  });
  final bool value;
  final ValueChanged<bool> onChanged;
  final String text;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
    value: value,
    onChanged: (v) => onChanged(v ?? false),
    controlAffinity: ListTileControlAffinity.leading,
    contentPadding: EdgeInsets.zero,
    dense: true,
    title: Text(
      text,
      style: const TextStyle(fontSize: 13.5, color: AppColors.ink),
    ),
  );
}
