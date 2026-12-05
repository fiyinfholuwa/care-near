import 'dart:async';
import 'dart:math' as math;

import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/geo.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../drug_safety.dart';
import 'mock_data.dart';

Future<void> _delay([Duration? d]) => Future.delayed(d ?? AppConfig.mockLatency);

String _id(String prefix) => '${prefix}_${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';

// ===================================================================== Auth

class MockAuthRepository implements AuthRepository {
  MockAuthRepository({this.onNewUser});

  /// Lets other demo repositories reset state for a brand-new account.
  final void Function(UserRole role)? onNewUser;

  UserRole _role = UserRole.patient;
  bool _isNew = false;

  @override
  Future<void> requestOtp(String phone) async {
    await _delay();
    if (phone.replaceAll(RegExp(r'\D'), '').length < 10) {
      throw ApiException('Enter a valid phone number.');
    }
    // Numbers ending in 0 behave as brand new accounts in the demo.
    _isNew = phone.trim().endsWith('0');
  }

  @override
  Future<AuthSession> verifyOtp({required String phone, required String code, required UserRole role}) async {
    await _delay();
    if (code != MockData.otpCode) throw ApiException('That code is not correct. Use ${MockData.otpCode} in the demo.');
    _role = role;
    if (_isNew) onNewUser?.call(role);
    return AuthSession(token: 'demo-token', user: _userFor(role), isNewUser: _isNew);
  }

  @override
  Future<AppUser> completeRegistration(RegistrationData data) async {
    await _delay();
    final base = _userFor(_role);
    return AppUser(
      id: base.id,
      name: data.role == UserRole.doctor && !data.name.startsWith('Dr.') ? 'Dr. ${data.name}' : data.name,
      phone: base.phone,
      role: data.role,
      email: data.email,
      avatarUrl: base.avatarUrl,
      dateOfBirth: data.dateOfBirth,
      sex: data.sex,
    );
  }

  @override
  Future<void> logout() async {}

  AppUser _userFor(UserRole role) => switch (role) {
        UserRole.doctor => MockData.doctorUser,
        UserRole.facility => MockData.facilityUser,
        UserRole.patient => MockData.patientUser,
      };
}

// ===================================================================== Facilities

class MockFacilityRepository implements FacilityRepository {
  final Set<String> _saved = {'fac_greenlife', 'fac_lab_yaba'};
  final List<FacilityReport> submittedReports = [];

  /// Demo facilities are re-anchored around whatever origin the user picks so
  /// manual location / pin drop always shows populated results.
  Facility _anchor(Facility f, LatLngPoint origin) => f.withLocation(LatLngPoint(
        origin.lat + (f.location.lat - MockData.origin.lat),
        origin.lng + (f.location.lng - MockData.origin.lng),
      ));

  NearbyFacility _measure(Facility f, LatLngPoint origin) {
    final d = Geo.haversineMeters(origin, f.location);
    return NearbyFacility(
      facility: f,
      distanceMeters: d,
      walkMinutes: f.routable ? Geo.walkMinutes(d) : null,
      driveMinutes: Geo.driveMinutes(d),
      openState: f.openStateAt(DateTime.now()),
    );
  }

  /// PRD §6.2 ranking: travel time 40%, open 20%, verified 15%, rating 15%.
  double _score(NearbyFacility n, int radius, TravelMode mode) {
    final t = (n.minutesFor(mode) ?? radius * 2).toDouble();
    final travel = 1 - (t / (radius * 2)).clamp(0, 1);
    return travel * .40 +
        (n.openState.isOpen ? 1 : 0) * .20 +
        (n.facility.isVerified ? 1 : 0) * .15 +
        (n.facility.rating / 5) * .15 +
        .10;
  }

  bool _matches(Facility f, NearbyQuery q) {
    if (f.verification == VerificationStatus.suspended) return false; // never shown
    if (f.category.isWellness != q.wellness) return false;
    if (q.categories.isNotEmpty && !q.categories.contains(f.category)) {
      final emergencyOk = q.categories.contains(FacilityCategory.emergency) && f.isEmergencyCapable;
      if (!emergencyOk) return false;
    }
    if (q.verifiedOnly && !f.isVerified) return false;
    if (q.only24h && !f.is24h) return false;
    if (q.openNow && !f.openStateAt(DateTime.now()).isOpen) return false;
    final text = q.text?.trim().toLowerCase();
    if (text != null && text.isNotEmpty) {
      final hay = '${f.name} ${f.category.label} ${f.services.join(' ')}'.toLowerCase();
      final needsPharmacy = ['paracetamol', 'drug', 'medicine', 'prescription'].any(text.contains);
      if (!hay.contains(text) && !(needsPharmacy && f.category == FacilityCategory.pharmacy)) return false;
    }
    return true;
  }

  @override
  Future<NearbyResult> nearby(NearbyQuery q) async {
    final sw = Stopwatch()..start();
    await _delay(const Duration(milliseconds: 380));

    final candidates = MockData.facilities
        .where((f) => _matches(f, q))
        .map((f) => _measure(_anchor(f, q.origin), q.origin))
        .toList();

    List<NearbyFacility> within(int minutes) => candidates.where((n) {
          final t = n.minutesFor(q.mode) ?? Geo.walkMinutes(n.distanceMeters);
          return t <= minutes;
        }).toList();

    var radius = q.radiusMinutes;
    var items = within(radius);
    // GEO-S1: auto-expand when fewer than 3 results.
    if (q.autoExpand) {
      for (final r in AppConfig.radiusChipsMinutes.where((r) => r > radius)) {
        if (items.length >= AppConfig.minNearbyResultsBeforeExpand) break;
        radius = r;
        items = within(r);
      }
    }

    items.sort((a, b) => _score(b, radius, q.mode).compareTo(_score(a, radius, q.mode)));
    return NearbyResult(
      items: items.take(q.limit).toList(),
      radiusMinutes: radius,
      requestedRadiusMinutes: q.radiusMinutes,
      latencyMs: sw.elapsedMilliseconds,
      routingFreshness: DateTime.now().subtract(const Duration(minutes: 3)),
    );
  }

  @override
  Future<Facility> getById(String id) async {
    await _delay(const Duration(milliseconds: 200));
    return MockData.facilities.firstWhere((f) => f.id == id, orElse: () => throw ApiException('Facility not found'));
  }

  @override
  Future<List<NearbyFacility>> nearestEmergency(LatLngPoint origin, {int limit = 3}) async {
    await _delay(const Duration(milliseconds: 250));
    final list = MockData.facilities
        .where((f) => f.isEmergencyCapable && f.verification != VerificationStatus.suspended)
        .map((f) => _measure(_anchor(f, origin), origin))
        .toList()
      ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return list.take(limit).toList();
  }

  @override
  Future<List<NearbyFacility>> nearestOpenPharmacies(LatLngPoint origin, {int limit = 5}) async {
    await _delay();
    final list = MockData.facilities
        .where((f) => f.category == FacilityCategory.pharmacy && f.verification != VerificationStatus.suspended)
        .map((f) => _measure(_anchor(f, origin), origin))
        .where((n) => n.openState.isOpen)
        .toList()
      ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return list.take(limit).toList();
  }

  @override
  Future<void> report(FacilityReport report) async {
    await _delay();
    submittedReports.add(report);
  }

  @override
  Future<List<Facility>> saved() async {
    await _delay(const Duration(milliseconds: 200));
    return MockData.facilities.where((f) => _saved.contains(f.id)).toList();
  }

  @override
  Future<Set<String>> savedIds() async => {..._saved};

  @override
  Future<void> toggleSaved(String facilityId) async {
    _saved.contains(facilityId) ? _saved.remove(facilityId) : _saved.add(facilityId);
  }

  @override
  Future<List<PlaceSuggestion>> searchPlaces(String text) async {
    await _delay(const Duration(milliseconds: 200));
    final t = text.toLowerCase();
    return MockData.lagosPlaces
        .where((p) => t.isEmpty || p.$1.toLowerCase().contains(t) || p.$2.toLowerCase().contains(t))
        .map((p) => PlaceSuggestion(p.$1, p.$2, p.$3))
        .toList();
  }
}

// ===================================================================== Doctors

class MockDoctorRepository implements DoctorRepository {
  final Set<String> _bookedSlotIds = {};

  void markBooked(String slotId) => _bookedSlotIds.add(slotId);
  void release(String slotId) => _bookedSlotIds.remove(slotId);
  bool isBooked(String slotId) => _bookedSlotIds.contains(slotId);

  @override
  Future<List<Doctor>> list(DoctorFilter f) async {
    await _delay();
    var list = MockData.doctors.where((d) {
      if (!d.isVerified) return false; // only verified doctors are listed
      if (f.specialty != null && d.specialty != f.specialty) return false;
      if (f.onlineOnly && !d.isOnline) return false;
      if (f.gender != null && d.gender != f.gender) return false;
      if (f.language != null && !d.languages.contains(f.language)) return false;
      if (f.maxFee != null && d.fee > f.maxFee!) return false;
      final q = f.query?.trim().toLowerCase();
      if (q != null && q.isNotEmpty && !'${d.name} ${d.specialty}'.toLowerCase().contains(q)) return false;
      return true;
    }).toList();

    switch (f.sort) {
      case DoctorSort.rating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case DoctorSort.priceLow:
        list.sort((a, b) => a.fee.compareTo(b.fee));
      case DoctorSort.experience:
        list.sort((a, b) => b.yearsExperience.compareTo(a.yearsExperience));
      case DoctorSort.recommended:
        list.sort((a, b) {
          if (a.isOnline != b.isOnline) return a.isOnline ? -1 : 1;
          return b.rating.compareTo(a.rating);
        });
    }
    return list;
  }

  @override
  Future<Doctor> getById(String id) async {
    await _delay(const Duration(milliseconds: 200));
    return MockData.doctor(id);
  }

  @override
  Future<List<Review>> reviews(String doctorId) async {
    await _delay(const Duration(milliseconds: 250));
    return MockData.reviews;
  }

  @override
  Future<List<TimeSlot>> slots(String doctorId, DateTime day) async {
    await _delay(const Duration(milliseconds: 300));
    final base = DateTime(day.year, day.month, day.day);
    final seed = doctorId.hashCode ^ day.day;
    final rnd = math.Random(seed);
    final now = DateTime.now();
    return [
      for (var m = 9 * 60; m < 20 * 60; m += 30)
        () {
          final start = base.add(Duration(minutes: m));
          final id = '${doctorId}_${start.toIso8601String()}';
          return TimeSlot(
            id: id,
            start: start,
            isAvailable: start.isAfter(now.add(const Duration(minutes: 15))) && rnd.nextDouble() > .3 && !isBooked(id),
          );
        }(),
    ];
  }

  @override
  Future<List<String>> specialties() async =>
      MockData.doctors.map((d) => d.specialty).toSet().toList()..sort();
}

// ===================================================================== Appointments

class MockAppointmentRepository implements AppointmentRepository {
  MockAppointmentRepository(this._doctors, this._payments);
  final MockDoctorRepository _doctors;
  final MockPaymentRepository _payments;
  final List<Appointment> _items = MockData.appointments();

  @override
  Future<List<Appointment>> list() async {
    await _delay();
    return [..._items]..sort((a, b) => a.start.compareTo(b.start));
  }

  @override
  Future<Appointment> book({
    required String doctorId,
    required TimeSlot slot,
    required ConsultChannel channel,
    required String reason,
    required PaymentMethod method,
  }) async {
    // 1. Reserve the slot (prevents double booking).
    if (_doctors.isBooked(slot.id)) throw ApiException('That slot was just taken. Please pick another time.');
    _doctors.markBooked(slot.id);

    final doctor = MockData.doctor(doctorId);
    // 2. Pay; release the reservation if payment fails.
    final pay = await _payments.pay(
      amount: doctor.fee,
      method: method,
      purpose: 'Appointment with ${doctor.name}',
      idempotencyKey: 'apt_${slot.id}',
    );
    if (!pay.isSuccess) {
      _doctors.release(slot.id);
      throw ApiException(pay.message ?? 'Payment failed. Your slot has been released.');
    }

    // 3. Confirm.
    final apt = Appointment(
      id: _id('apt'),
      doctor: doctor,
      start: slot.start,
      channel: channel,
      status: AppointmentStatus.confirmed,
      fee: doctor.fee,
      reason: reason,
    );
    _items.add(apt);
    return apt;
  }

  @override
  Future<Appointment> reschedule(String appointmentId, TimeSlot slot) async {
    await _delay();
    final i = _items.indexWhere((a) => a.id == appointmentId);
    _items[i] = _items[i].copyWith(start: slot.start, status: AppointmentStatus.rescheduled);
    return _items[i];
  }

  @override
  Future<void> cancel(String appointmentId) async {
    await _delay();
    final i = _items.indexWhere((a) => a.id == appointmentId);
    _items[i] = _items[i].copyWith(status: AppointmentStatus.cancelled);
  }
}

// ===================================================================== Consultations

class MockConsultationRepository implements ConsultationRepository {
  final List<Consultation> _consults = [...MockData.consultations];
  final Map<String, List<ChatMessage>> _messages = {};
  final Map<String, StreamController<List<ChatMessage>>> _streams = {};

  @override
  int get instantConsultFee => 5000;

  @override
  List<Symptom> get symptoms => MockData.symptoms;

  @override
  Future<TriageResult> triage(TriageRequest r) async {
    await _delay(const Duration(milliseconds: 300));
    String? rule;
    for (final id in r.symptomIds) {
      final s = MockData.symptoms.firstWhere((s) => s.id == id);
      if (s.isRedFlag) {
        rule = switch (id) {
          'chest_pain' => 'RF_CHEST',
          'breathing' => 'RF_BREATHING',
          'bleeding' => 'RF_BLEEDING',
          'stroke' => 'RF_STROKE',
          _ => 'RF_SUICIDE',
        };
        break;
      }
    }
    final text = r.description.toLowerCase();
    rule ??= MockData.redFlagKeywords.entries.where((e) => text.contains(e.key)).map((e) => e.value).firstOrNull;
    if (rule != null) {
      return TriageResult(
        isRedFlag: true,
        ruleId: rule,
        guidance: MockData.redFlagGuidance[rule] ?? MockData.redFlagGuidance['RF_CHEST']!,
      );
    }
    final specialty = r.symptomIds.map((id) => MockData.symptomSpecialty[id]).whereType<String>().firstOrNull;
    return TriageResult(isRedFlag: false, suggestedSpecialty: specialty ?? 'General Practice');
  }

  @override
  Stream<QueueStatus> requestInstant({
    required TriageRequest triage,
    required ConsultChannel channel,
    required String paymentReference,
  }) async* {
    final ticket = _id('tkt');
    // Simulated waiting room: position 3 → 1, then a doctor accepts.
    for (var pos = 3; pos >= 1; pos--) {
      yield QueueStatus(ticketId: ticket, phase: QueuePhase.waiting, position: pos, estimatedWaitSeconds: pos * 50);
      await Future.delayed(const Duration(seconds: 2));
    }
    final doctor = MockData.doctors.firstWhere((d) => d.isOnline);
    final consult = Consultation(
      id: _id('con'),
      doctor: doctor,
      channel: channel,
      status: ConsultationStatus.active,
      startedAt: DateTime.now(),
      reason: triage.description.isEmpty ? 'Instant consult' : triage.description,
    );
    _consults.insert(0, consult);
    _seedChat(consult);
    yield QueueStatus(ticketId: ticket, phase: QueuePhase.matched, position: 0, estimatedWaitSeconds: 0, doctor: doctor, consultationId: consult.id);
    await Future.delayed(const Duration(milliseconds: 1500));
    yield QueueStatus(ticketId: ticket, phase: QueuePhase.connected, position: 0, estimatedWaitSeconds: 0, doctor: doctor, consultationId: consult.id);
  }

  void _seedChat(Consultation c) {
    _messages[c.id] = [
      ChatMessage(id: _id('m'), senderId: 'system', text: '${c.doctor.name} joined the consultation', sentAt: DateTime.now(), kind: MessageKind.system),
      ChatMessage(id: _id('m'), senderId: c.doctor.id, text: "Hello, I'm ${c.doctor.name.replaceAll('Dr. ', 'Dr ')}. I've read your notes – how are you feeling right now?", sentAt: DateTime.now()),
    ];
  }

  StreamController<List<ChatMessage>> _ctrl(String id) => _streams.putIfAbsent(id, () => StreamController<List<ChatMessage>>.broadcast());

  @override
  Stream<List<ChatMessage>> messages(String consultationId) async* {
    _messages.putIfAbsent(consultationId, () {
      final c = _consults.firstWhere((c) => c.id == consultationId);
      return [
        ChatMessage(id: 'h1', senderId: 'me', text: c.reason, sentAt: c.startedAt, isRead: true),
        ChatMessage(id: 'h2', senderId: c.doctor.id, text: c.summary ?? 'Thanks – let me take a look.', sentAt: c.startedAt.add(const Duration(minutes: 3))),
      ];
    });
    yield [..._messages[consultationId]!];
    yield* _ctrl(consultationId).stream;
  }

  static const _replies = [
    'Thanks for sharing. Have you taken any medication for this so far?',
    'Any allergies to medicines I should know about?',
    'Okay. I will send a prescription shortly and you will see the nearest open pharmacies.',
    'Drink plenty of fluids and rest. Message me here if anything changes in the next 72 hours.',
  ];

  @override
  Future<void> sendMessage(String consultationId, String text, {MessageKind kind = MessageKind.text}) async {
    final list = _messages.putIfAbsent(consultationId, () => []);
    list.add(ChatMessage(id: _id('m'), senderId: 'me', text: text, sentAt: DateTime.now(), kind: kind));
    _ctrl(consultationId).add([...list]);

    // Read receipt, then simulated doctor reply.
    await Future.delayed(const Duration(milliseconds: 700));
    final idx = list.length - 1;
    list[idx] = ChatMessage(id: list[idx].id, senderId: 'me', text: text, sentAt: list[idx].sentAt, kind: kind, isRead: true);
    _ctrl(consultationId).add([...list]);

    final c = _consults.firstWhere((c) => c.id == consultationId, orElse: () => MockData.consultations.first);
    final mine = list.where((m) => m.senderId == 'me').length;
    await Future.delayed(const Duration(milliseconds: 1600));
    list.add(ChatMessage(id: _id('m'), senderId: c.doctor.id, text: _replies[(mine - 1) % _replies.length], sentAt: DateTime.now()));
    _ctrl(consultationId).add([...list]);
  }

  @override
  Future<Consultation> getById(String id) async {
    await _delay(const Duration(milliseconds: 150));
    return _consults.firstWhere((c) => c.id == id);
  }

  @override
  Future<List<Consultation>> history() async {
    await _delay();
    return [..._consults];
  }

  Consultation _update(String id, Consultation Function(Consultation) f) {
    final i = _consults.indexWhere((c) => c.id == id);
    _consults[i] = f(_consults[i]);
    return _consults[i];
  }

  @override
  Future<Consultation> markInterrupted(String id, {required bool movedToChat}) async {
    await _delay(const Duration(milliseconds: 200));
    return _update(id, (c) => c.copyWith(
          status: movedToChat ? ConsultationStatus.active : ConsultationStatus.interrupted,
          channel: movedToChat ? ConsultChannel.chat : null,
        ));
  }

  @override
  Future<Consultation> complete(String id) async {
    await _delay();
    return _update(id, (c) => c.copyWith(
          status: ConsultationStatus.completed,
          endedAt: DateTime.now(),
          summary: c.summary ?? 'Likely viral upper respiratory infection. Rest, fluids and paracetamol for fever. '
              'Return or message within 72 hours if symptoms worsen.',
          prescriptionId: c.prescriptionId ?? 'rx_001',
          followUpUntil: DateTime.now().add(const Duration(hours: AppConfig.followUpWindowHours)),
        ));
  }

  @override
  Future<void> rate(String id, int stars, String comment) async {
    await _delay();
    _update(id, (c) => c.copyWith(rating: stars));
  }
}

// ===================================================================== Prescriptions

class MockPrescriptionRepository implements PrescriptionRepository {
  final List<Prescription> items = [...MockData.prescriptions];

  @override
  Future<List<Prescription>> list() async {
    await _delay();
    return [...items]..sort((a, b) => b.issuedAt.compareTo(a.issuedAt));
  }

  @override
  Future<Prescription> getById(String id) async {
    await _delay(const Duration(milliseconds: 200));
    return items.firstWhere((p) => p.id == id, orElse: () => throw ApiException('Prescription not found'));
  }
}

// ===================================================================== Payments

class MockPaymentRepository implements PaymentRepository {
  int _balance = 12500;
  final List<WalletTransaction> _tx = [...MockData.walletTransactions];
  final Map<String, PaymentResult> _byIdempotencyKey = {};

  @override
  List<SubscriptionPlan> get plans => MockData.plans;

  @override
  Future<Wallet> wallet() async {
    await _delay(const Duration(milliseconds: 250));
    return Wallet(balance: _balance, transactions: [..._tx]);
  }

  @override
  Future<PaymentResult> pay({
    required int amount,
    required PaymentMethod method,
    required String purpose,
    required String idempotencyKey,
  }) async {
    // Duplicate-safe: the same key always returns the first result.
    final existing = _byIdempotencyKey[idempotencyKey];
    if (existing != null) return existing;

    await _delay(const Duration(milliseconds: 1200));
    final PaymentResult result;
    if (method == PaymentMethod.wallet && _balance < amount) {
      result = PaymentResult(reference: _id('pay'), status: PaymentStatus.failed, amount: amount, message: 'Insufficient wallet balance. Top up or choose another method.');
    } else {
      if (method == PaymentMethod.wallet) _balance -= amount;
      _tx.insert(0, WalletTransaction(id: _id('t'), title: purpose, amount: amount, date: DateTime.now(), type: TransactionType.debit));
      result = PaymentResult(reference: _id('pay'), status: PaymentStatus.success, amount: amount);
    }
    _byIdempotencyKey[idempotencyKey] = result;
    return result;
  }

  @override
  Future<Wallet> topUp(int amount, PaymentMethod method) async {
    await _delay(const Duration(milliseconds: 1000));
    _balance += amount;
    _tx.insert(0, WalletTransaction(id: _id('t'), title: 'Wallet top-up (${method.label.toLowerCase()})', amount: amount, date: DateTime.now(), type: TransactionType.credit));
    return Wallet(balance: _balance, transactions: [..._tx]);
  }
}

// ===================================================================== Profile

class MockProfileRepository implements ProfileRepository {
  final List<FamilyMember> _family = [...MockData.family];

  @override
  Future<HealthProfile> healthProfile() async {
    await _delay();
    return MockData.healthProfile;
  }

  @override
  Future<List<FamilyMember>> family() async {
    await _delay(const Duration(milliseconds: 200));
    return [..._family];
  }

  @override
  Future<FamilyMember> addFamilyMember(String name, String relation, int age) async {
    await _delay();
    if (_family.length >= 6) throw ApiException('You can add up to 6 dependants.');
    final m = FamilyMember(id: _id('fam'), name: name, relation: relation, age: age);
    _family.add(m);
    return m;
  }

  @override
  Future<List<EmergencyContact>> emergencyContacts() async {
    await _delay(const Duration(milliseconds: 150));
    return MockData.emergencyContacts;
  }

  @override
  Future<String> shareLiveLocation(LatLngPoint point) async {
    await _delay();
    return 'https://carenear.ng/live/${_id('loc')}';
  }

  @override
  Future<List<AppNotification>> notifications() async {
    await _delay(const Duration(milliseconds: 200));
    return MockData.notifications;
  }

  @override
  List<HealthTip> get healthTips => MockData.tips;
}

// ===================================================================== Doctor practice

class MockPracticeRepository implements PracticeRepository {
  MockPracticeRepository(this._prescriptions);
  final MockPrescriptionRepository _prescriptions;

  bool _online = false;
  int _balance = 61200;
  final List<Payout> _payouts = [...MockData.payouts];
  final Map<String, String> _consultToRequest = {};

  DoctorPracticeProfile _profile() => DoctorPracticeProfile(
        doctor: MockData.doctors.first,
        verificationStep: DoctorVerificationStep.live,
        isOnline: _online,
        todayConsults: 4,
        acceptanceRate: .92,
        slotMinutes: 20,
      );

  @override
  Future<DoctorPracticeProfile> profile() async {
    await _delay(const Duration(milliseconds: 250));
    return _profile();
  }

  @override
  Future<DoctorPracticeProfile> setOnline(bool online) async {
    await _delay(const Duration(milliseconds: 300));
    _online = online;
    return _profile();
  }

  @override
  Stream<ConsultRequest> incomingRequests() async* {
    var i = 0;
    await Future.delayed(const Duration(seconds: 3));
    while (_online) {
      final r = MockData.requestPool[i % MockData.requestPool.length];
      yield ConsultRequest(
        id: '${r.id}_${DateTime.now().millisecondsSinceEpoch}',
        patientName: r.patientName,
        patientAge: r.patientAge,
        patientSex: r.patientSex,
        symptoms: r.symptoms,
        triageSummary: r.triageSummary,
        channel: r.channel,
        fee: r.fee,
        receivedAt: DateTime.now(),
        patientPhotoUrl: r.patientPhotoUrl,
      );
      i++;
      await Future.delayed(const Duration(seconds: 25));
    }
  }

  String _poolId(String requestId) => requestId.split('_').take(2).join('_');

  @override
  Future<String> accept(String requestId) async {
    await _delay(const Duration(milliseconds: 400));
    final consultId = _id('con');
    _consultToRequest[consultId] = _poolId(requestId);
    return consultId;
  }

  @override
  Future<void> decline(String requestId) async => _delay(const Duration(milliseconds: 200));

  @override
  Future<PatientChart> chartForConsultation(String consultationId) async {
    await _delay(const Duration(milliseconds: 300));
    final reqId = _consultToRequest[consultationId] ?? 'req_1';
    return MockData.charts[reqId] ?? MockData.charts['req_1']!;
  }

  @override
  Future<List<Appointment>> schedule(DateTime day) async {
    await _delay(const Duration(milliseconds: 300));
    if (day.weekday == DateTime.sunday) return [];
    return MockData.doctorSchedule(day);
  }

  List<AvailabilityBlock> _availability = [...MockData.availability];

  @override
  Future<List<AvailabilityBlock>> availability() async {
    await _delay(const Duration(milliseconds: 200));
    return [..._availability];
  }

  @override
  Future<void> saveAvailability(List<AvailabilityBlock> blocks, int slotMinutes) async {
    await _delay();
    _availability = [...blocks];
  }

  @override
  Future<List<PatientSummary>> patients() async {
    await _delay();
    return MockData.patients;
  }

  @override
  Future<List<Drug>> searchDrugs(String query) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final q = query.trim().toLowerCase();
    return MockData.drugs.where((d) => q.isEmpty || d.name.toLowerCase().contains(q) || d.drugClass.toLowerCase().contains(q)).toList();
  }

  @override
  List<SafetyWarning> checkDrug(Drug drug, PatientChart chart) => DrugSafety.check(drug, chart);

  @override
  Future<Prescription> issuePrescription({
    required String consultationId,
    required List<PrescriptionItem> items,
    required SoapNote note,
    String? diagnosis,
    List<String> acknowledgedWarnings = const [],
  }) async {
    await _delay(const Duration(milliseconds: 900));
    final chart = await chartForConsultation(consultationId);
    final rand = math.Random();
    String code() => List.generate(5, (_) => 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'[rand.nextInt(32)]).join();
    final rx = Prescription(
      id: _id('rx'),
      code: 'CN-RX-${code()}',
      doctorName: MockData.doctorUser.name,
      doctorLicence: MockData.doctors.first.licenceNumber,
      patientName: chart.name,
      issuedAt: DateTime.now(),
      items: items,
      signature: 'sig_${code().toLowerCase()}',
      consultationId: consultationId,
      diagnosis: diagnosis,
    );
    _prescriptions.items.add(rx);
    final fee = 5000;
    _balance += fee - (fee * AppConfig.platformCommissionRate).round();
    return rx;
  }

  @override
  Future<void> escalateRedFlag(String consultationId) async => _delay();

  @override
  Future<EarningsSummary> earnings() async {
    await _delay();
    final entries = MockData.earningEntries();
    final now = DateTime.now();
    int sumWhere(bool Function(EarningEntry) f) => entries.where(f).fold(0, (s, e) => s + e.net);
    final series = [
      for (var d = 6; d >= 0; d--)
        sumWhere((e) {
          final day = now.subtract(Duration(days: d));
          return e.date.year == day.year && e.date.month == day.month && e.date.day == day.day;
        }),
    ];
    return EarningsSummary(
      availableBalance: _balance,
      todayNet: series.last,
      weekNet: series.fold(0, (a, b) => a + b),
      monthNet: sumWhere((e) => now.difference(e.date).inDays < 30),
      entries: entries,
      payouts: [..._payouts],
      weeklySeries: series,
      minPayout: 10000,
    );
  }

  @override
  Future<Payout> requestPayout(int amount) async {
    await _delay(const Duration(milliseconds: 900));
    if (amount < 10000) throw ApiException('Minimum payout is ₦10,000.');
    if (amount > _balance) throw ApiException('Amount is more than your available balance.');
    _balance -= amount;
    final p = Payout(id: _id('po'), amount: amount, requestedAt: DateTime.now(), status: PayoutStatus.processing, bank: 'GTBank ••••4821');
    _payouts.insert(0, p);
    return p;
  }
}
