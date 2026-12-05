// HTTP implementations of the repository contracts against the CareNear
// REST API (PRD §7.3, all routes under /api/v1). Enable with
// `--dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://…`.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/utils/geo.dart';
import '../drug_safety.dart';
import '../mock/mock_data.dart';
import '../mock/mock_facility_owner_repository.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';

typedef _Json = Map<String, dynamic>;

List<T> _list<T>(dynamic data, T Function(_Json) parse) =>
    (data as List).map((e) => parse(e as _Json)).toList();

/// Polls [fetch] every [every] until [isDone] returns true. Used for the
/// waiting room, chat and doctor request feed. Swap for a WebSocket stream
/// when the realtime gateway is available – the repository contract stays the same.
Stream<T> _poll<T>(Future<T> Function() fetch, {Duration every = const Duration(seconds: 3), bool Function(T)? isDone}) async* {
  while (true) {
    final v = await fetch();
    yield v;
    if (isDone?.call(v) ?? false) return;
    await Future.delayed(every);
  }
}

// ===================================================================== Auth

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._api);
  final ApiClient _api;

  @override
  Future<void> requestOtp(String phone) => _api.post('/auth/otp', body: {'phone': phone});

  @override
  Future<AuthSession> verifyOtp({required String phone, required String code, required UserRole role}) async {
    final s = AuthSession.fromJson(await _api.post('/auth/otp/verify', body: {'phone': phone, 'code': code, 'role': role.name}) as _Json);
    _api.token = s.token;
    return s;
  }

  @override
  Future<AppUser> completeRegistration(RegistrationData data) async =>
      AppUser.fromJson(await _api.post('/auth/register', body: data.toJson()) as _Json);

  @override
  Future<void> logout() async {
    await _api.post('/auth/logout');
    _api.token = null;
  }
}

// ===================================================================== Facilities

class ApiFacilityRepository implements FacilityRepository {
  ApiFacilityRepository(this._api);
  final ApiClient _api;

  @override
  Future<NearbyResult> nearby(NearbyQuery q) async {
    final sw = Stopwatch()..start();
    final d = await _api.get('/facilities/nearby', query: q.toQueryParams()) as _Json;
    return NearbyResult(
      items: _list(d['items'], NearbyFacility.fromJson),
      radiusMinutes: d['radiusMinutes'] as int,
      requestedRadiusMinutes: q.radiusMinutes,
      latencyMs: sw.elapsedMilliseconds,
      routingFreshness: DateTime.parse(d['routingFreshness'] as String),
    );
  }

  @override
  Future<Facility> getById(String id) async => Facility.fromJson(await _api.get('/facilities/$id') as _Json);

  @override
  Future<List<NearbyFacility>> nearestEmergency(LatLngPoint origin, {int limit = 3}) async => _list(
      await _api.get('/facilities/emergency/nearest', query: {...origin.toJson(), 'limit': limit}), NearbyFacility.fromJson);

  @override
  Future<List<NearbyFacility>> nearestOpenPharmacies(LatLngPoint origin, {int limit = 5}) async {
    final d = await _api.get('/facilities/nearby', query: {
      ...origin.toJson(),
      'category': 'pharmacy',
      'openNow': true,
      'limit': limit,
      'sort': 'distance',
    }) as _Json;
    return _list(d['items'], NearbyFacility.fromJson);
  }

  @override
  Future<void> report(FacilityReport report) => _api.post('/facilities/${report.facilityId}/reports', body: report.toJson());

  @override
  Future<List<Facility>> saved() async => _list(await _api.get('/patients/me/saved-facilities'), Facility.fromJson);

  @override
  Future<Set<String>> savedIds() async => (await saved()).map((f) => f.id).toSet();

  @override
  Future<void> toggleSaved(String facilityId) => _api.post('/patients/me/saved-facilities/$facilityId/toggle');

  @override
  Future<List<PlaceSuggestion>> searchPlaces(String text) async => _list(
        await _api.get('/locations/search', query: {'q': text}),
        (j) => PlaceSuggestion(j['title'] as String, j['subtitle'] as String? ?? '', LatLngPoint.fromJson(j['point'] as _Json)),
      );
}

// ===================================================================== Doctors

class ApiDoctorRepository implements DoctorRepository {
  ApiDoctorRepository(this._api);
  final ApiClient _api;

  @override
  Future<List<Doctor>> list(DoctorFilter filter) async =>
      _list(await _api.get('/doctors', query: filter.toQueryParams()), Doctor.fromJson);

  @override
  Future<Doctor> getById(String id) async => Doctor.fromJson(await _api.get('/doctors/$id') as _Json);

  @override
  Future<List<Review>> reviews(String doctorId) async => _list(await _api.get('/doctors/$doctorId/reviews'), Review.fromJson);

  @override
  Future<List<TimeSlot>> slots(String doctorId, DateTime day) async => _list(
      await _api.get('/doctors/$doctorId/slots', query: {'date': day.toIso8601String().substring(0, 10)}), TimeSlot.fromJson);

  @override
  Future<List<String>> specialties() async => List<String>.from(await _api.get('/doctors/specialties') as List);
}

// ===================================================================== Appointments

class ApiAppointmentRepository implements AppointmentRepository {
  ApiAppointmentRepository(this._api);
  final ApiClient _api;

  @override
  Future<List<Appointment>> list() async => _list(await _api.get('/appointments'), Appointment.fromJson);

  @override
  Future<Appointment> book({
    required String doctorId,
    required TimeSlot slot,
    required ConsultChannel channel,
    required String reason,
    required PaymentMethod method,
  }) async =>
      Appointment.fromJson(await _api.post('/appointments',
          idempotencyKey: 'apt_${slot.id}',
          body: {
            'doctorId': doctorId,
            'slotId': slot.id,
            'channel': channel.name,
            'reason': reason,
            'paymentMethod': method.name,
          }) as _Json);

  @override
  Future<Appointment> reschedule(String appointmentId, TimeSlot slot) async =>
      Appointment.fromJson(await _api.post('/appointments/$appointmentId/reschedule', body: {'slotId': slot.id}) as _Json);

  @override
  Future<void> cancel(String appointmentId) => _api.post('/appointments/$appointmentId/cancel');
}

// ===================================================================== Consultations

class ApiConsultationRepository implements ConsultationRepository {
  ApiConsultationRepository(this._api);
  final ApiClient _api;

  // Symptom catalogue and red-flag rules ship with the app so that emergency
  // guidance shows even offline (KR: 100% within 10 seconds).
  @override
  List<Symptom> get symptoms => MockData.symptoms;

  @override
  int get instantConsultFee => 5000;

  @override
  Future<TriageResult> triage(TriageRequest request) async =>
      TriageResult.fromJson(await _api.post('/consultations/triage', body: request.toJson()) as _Json);

  @override
  Stream<QueueStatus> requestInstant({
    required TriageRequest triage,
    required ConsultChannel channel,
    required String paymentReference,
  }) async* {
    final created = QueueStatus.fromJson(await _api.post('/consultations/instant', body: {
      'triage': triage.toJson(),
      'channel': channel.name,
      'paymentReference': paymentReference,
    }) as _Json);
    yield created;
    yield* _poll(
      () async => QueueStatus.fromJson(await _api.get('/consultations/queue/${created.ticketId}') as _Json),
      isDone: (s) => s.phase == QueuePhase.connected || s.phase == QueuePhase.timedOut,
    );
  }

  @override
  Future<Consultation> getById(String id) async => Consultation.fromJson(await _api.get('/consultations/$id') as _Json);

  @override
  Future<List<Consultation>> history() async => _list(await _api.get('/consultations'), Consultation.fromJson);

  @override
  Stream<List<ChatMessage>> messages(String consultationId) =>
      _poll(() async => _list(await _api.get('/consultations/$consultationId/messages'), ChatMessage.fromJson));

  @override
  Future<void> sendMessage(String consultationId, String text, {MessageKind kind = MessageKind.text}) =>
      _api.post('/consultations/$consultationId/messages', body: {'text': text, 'kind': kind.name});

  @override
  Future<Consultation> markInterrupted(String consultationId, {required bool movedToChat}) async => Consultation.fromJson(
      await _api.post('/consultations/$consultationId/interrupted', body: {'movedToChat': movedToChat}) as _Json);

  @override
  Future<Consultation> complete(String consultationId) async =>
      Consultation.fromJson(await _api.post('/consultations/$consultationId/complete') as _Json);

  @override
  Future<void> rate(String consultationId, int stars, String comment) =>
      _api.post('/consultations/$consultationId/reviews', body: {'stars': stars, 'comment': comment});
}

// ===================================================================== Prescriptions

class ApiPrescriptionRepository implements PrescriptionRepository {
  ApiPrescriptionRepository(this._api);
  final ApiClient _api;

  @override
  Future<List<Prescription>> list() async => _list(await _api.get('/medical-records/prescriptions'), Prescription.fromJson);

  @override
  Future<Prescription> getById(String id) async =>
      Prescription.fromJson(await _api.get('/medical-records/prescriptions/$id') as _Json);
}

// ===================================================================== Payments

class ApiPaymentRepository implements PaymentRepository {
  ApiPaymentRepository(this._api);
  final ApiClient _api;

  Wallet _wallet(_Json j) => Wallet(balance: j['balance'] as int, transactions: _list(j['transactions'], WalletTransaction.fromJson));

  @override
  Future<Wallet> wallet() async => _wallet(await _api.get('/payments/wallet') as _Json);

  @override
  Future<PaymentResult> pay({
    required int amount,
    required PaymentMethod method,
    required String purpose,
    required String idempotencyKey,
  }) async {
    // The server initialises the gateway charge and verifies it (webhook +
    // verify call) before returning success.
    return PaymentResult.fromJson(await _api.post('/payments',
        idempotencyKey: idempotencyKey,
        body: {'amount': amount, 'method': method.name, 'purpose': purpose}) as _Json);
  }

  @override
  Future<Wallet> topUp(int amount, PaymentMethod method) async =>
      _wallet(await _api.post('/payments/wallet/top-up', body: {'amount': amount, 'method': method.name}) as _Json);

  @override
  List<SubscriptionPlan> get plans => MockData.plans;
}

// ===================================================================== Profile

class ApiProfileRepository implements ProfileRepository {
  ApiProfileRepository(this._api);
  final ApiClient _api;

  @override
  Future<HealthProfile> healthProfile() async {
    final j = await _api.get('/medical-records/me') as _Json;
    return HealthProfile(
      bloodGroup: j['bloodGroup'] as String? ?? '-',
      genotype: j['genotype'] as String? ?? '-',
      allergies: _list(j['allergies'], Allergy.fromJson),
      conditions: List<String>.from(j['conditions'] as List? ?? const []),
      medications: List<String>.from(j['medications'] as List? ?? const []),
      vitals: _list(j['vitals'], (v) => Vital(
            label: v['label'] as String,
            value: v['value'].toString(),
            unit: v['unit'] as String? ?? '',
            recordedAt: DateTime.parse(v['recordedAt'] as String),
            icon: Icons.monitor_heart_rounded,
          )),
      documents: _list(j['documents'], MedicalDocument.fromJson),
    );
  }

  @override
  Future<List<FamilyMember>> family() async => _list(await _api.get('/patients/me/dependants'), FamilyMember.fromJson);

  @override
  Future<FamilyMember> addFamilyMember(String name, String relation, int age) async => FamilyMember.fromJson(
      await _api.post('/patients/me/dependants', body: {'name': name, 'relation': relation, 'age': age}) as _Json);

  @override
  Future<List<EmergencyContact>> emergencyContacts() async =>
      _list(await _api.get('/patients/me/emergency-contacts'), EmergencyContact.fromJson);

  @override
  Future<String> shareLiveLocation(LatLngPoint point) async =>
      (await _api.post('/locations/live-share', body: point.toJson()) as _Json)['url'] as String;

  @override
  Future<List<AppNotification>> notifications() async => _list(await _api.get('/notifications'), AppNotification.fromJson);

  @override
  List<HealthTip> get healthTips => MockData.tips;
}

// ===================================================================== Doctor practice

class ApiPracticeRepository implements PracticeRepository {
  ApiPracticeRepository(this._api);
  final ApiClient _api;
  bool _online = false;

  DoctorPracticeProfile _profile(_Json j) => DoctorPracticeProfile(
        doctor: Doctor.fromJson(j['doctor'] as _Json),
        verificationStep: DoctorVerificationStep.values.byName(j['verificationStep'] as String),
        isOnline: j['isOnline'] as bool,
        todayConsults: j['todayConsults'] as int? ?? 0,
        acceptanceRate: (j['acceptanceRate'] as num? ?? 0).toDouble(),
        slotMinutes: j['slotMinutes'] as int? ?? 20,
      );

  @override
  Future<DoctorPracticeProfile> profile() async {
    final p = _profile(await _api.get('/doctors/me') as _Json);
    _online = p.isOnline;
    return p;
  }

  @override
  Future<DoctorPracticeProfile> setOnline(bool online) async {
    final p = _profile(await _api.patch('/doctors/me/status', body: {'online': online}) as _Json);
    _online = p.isOnline;
    return p;
  }

  @override
  Stream<ConsultRequest> incomingRequests() async* {
    final seen = <String>{};
    while (_online) {
      final list = _list(await _api.get('/doctors/me/requests'), ConsultRequest.fromJson);
      for (final r in list.where((r) => seen.add(r.id))) {
        yield r;
      }
      await Future.delayed(const Duration(seconds: 3));
    }
  }

  @override
  Future<String> accept(String requestId) async =>
      (await _api.post('/doctors/me/requests/$requestId/accept') as _Json)['consultationId'] as String;

  @override
  Future<void> decline(String requestId) => _api.post('/doctors/me/requests/$requestId/decline');

  @override
  Future<PatientChart> chartForConsultation(String consultationId) async {
    final j = await _api.get('/consultations/$consultationId/chart') as _Json;
    return PatientChart(
      patientId: j['patientId'] as String,
      name: j['name'] as String,
      age: j['age'] as int,
      sex: j['sex'] as String,
      bloodGroup: j['bloodGroup'] as String? ?? '-',
      photoUrl: j['photoUrl'] as String?,
      allergies: _list(j['allergies'], Allergy.fromJson),
      conditions: List<String>.from(j['conditions'] as List? ?? const []),
      currentMedications: List<String>.from(j['currentMedications'] as List? ?? const []),
      pastConsults: List<String>.from(j['pastConsults'] as List? ?? const []),
    );
  }

  @override
  Future<List<Appointment>> schedule(DateTime day) async => _list(
      await _api.get('/doctors/me/appointments', query: {'date': day.toIso8601String().substring(0, 10)}), Appointment.fromJson);

  @override
  Future<List<AvailabilityBlock>> availability() async => _list(
        await _api.get('/doctors/me/availability'),
        (j) => AvailabilityBlock(weekday: j['weekday'] as int, startMinute: j['start'] as int, endMinute: j['end'] as int),
      );

  @override
  Future<void> saveAvailability(List<AvailabilityBlock> blocks, int slotMinutes) => _api.post('/doctors/me/availability',
      body: {'slotMinutes': slotMinutes, 'blocks': blocks.map((b) => b.toJson()).toList()});

  @override
  Future<List<PatientSummary>> patients() async => _list(
        await _api.get('/doctors/me/patients'),
        (j) => PatientSummary(
          id: j['id'] as String,
          name: j['name'] as String,
          age: j['age'] as int,
          sex: j['sex'] as String,
          lastConsult: DateTime.parse(j['lastConsult'] as String),
          lastReason: j['lastReason'] as String? ?? '',
          photoUrl: j['photoUrl'] as String?,
          followUpDue: j['followUpDue'] == null ? null : DateTime.parse(j['followUpDue'] as String),
        ),
      );

  @override
  Future<List<Drug>> searchDrugs(String query) async => _list(await _api.get('/drugs', query: {'q': query}), Drug.fromJson);

  @override
  List<SafetyWarning> checkDrug(Drug drug, PatientChart chart) => DrugSafety.check(drug, chart);

  @override
  Future<Prescription> issuePrescription({
    required String consultationId,
    required List<PrescriptionItem> items,
    required SoapNote note,
    String? diagnosis,
    List<String> acknowledgedWarnings = const [],
  }) async =>
      Prescription.fromJson(await _api.post('/consultations/$consultationId/prescriptions',
          idempotencyKey: 'rx_$consultationId',
          body: {
            'items': items.map((i) => i.toJson()).toList(),
            'note': note.toJson(),
            'diagnosis': diagnosis,
            'acknowledgedWarnings': acknowledgedWarnings,
          }) as _Json);

  @override
  Future<void> escalateRedFlag(String consultationId) => _api.post('/consultations/$consultationId/red-flag');

  @override
  Future<EarningsSummary> earnings() async {
    final j = await _api.get('/payouts/earnings') as _Json;
    return EarningsSummary(
      availableBalance: j['availableBalance'] as int,
      todayNet: j['todayNet'] as int,
      weekNet: j['weekNet'] as int,
      monthNet: j['monthNet'] as int,
      entries: _list(j['entries'], EarningEntry.fromJson),
      payouts: _list(j['payouts'], Payout.fromJson),
      weeklySeries: List<int>.from(j['weeklySeries'] as List),
      minPayout: j['minPayout'] as int,
    );
  }

  @override
  Future<Payout> requestPayout(int amount) async =>
      Payout.fromJson(await _api.post('/payouts', idempotencyKey: 'po_${DateTime.now().millisecondsSinceEpoch}', body: {'amount': amount}) as _Json);
}

// ===================================================================== Facility owners

class ApiFacilityOwnerRepository implements FacilityOwnerRepository {
  ApiFacilityOwnerRepository(this._api);
  final ApiClient _api;

  @override
  Future<FacilityWorkspace> workspace() async {
    final j = await _api.get('/facilities/me/workspace') as _Json;
    final stats = j['stats'] as _Json?;
    final sub = j['subscription'] as _Json?;
    return FacilityWorkspace(
      application: j['application'] == null ? null : FacilityApplication.fromJson(j['application'] as _Json),
      facility: j['facility'] == null ? null : Facility.fromJson(j['facility'] as _Json),
      stats: stats == null
          ? null
          : ListingStats(
              views: stats['views'] as int,
              calls: stats['calls'] as int,
              directions: stats['directions'] as int,
              saves: stats['saves'] as int,
              dailyViews: List<int>.from(stats['dailyViews'] as List),
              prescriptionHandoffs: stats['prescriptionHandoffs'] as int? ?? 0,
              searchAppearances: stats['searchAppearances'] as int? ?? 0,
            ),
      subscription: sub == null
          ? null
          : FacilitySubscription(planId: sub['planId'] as String, renewsAt: DateTime.parse(sub['renewsAt'] as String), active: sub['active'] as bool),
      changeRequests: _list(j['changeRequests'] ?? const [], (c) => ChangeRequest(
            id: c['id'] as String,
            summary: c['summary'] as String,
            submittedAt: DateTime.parse(c['submittedAt'] as String),
            status: ApplicationStatus.fromString(c['status'] as String?),
          )),
      openReports: j['openReports'] as int? ?? 0,
    );
  }

  @override
  Future<List<Facility>> searchClaimable(String query) async =>
      _list(await _api.get('/facilities/claimable', query: {'q': query}), Facility.fromJson);

  @override
  Future<List<DuplicateCandidate>> findDuplicates(String name, LatLngPoint location) async => _list(
        await _api.get('/facilities/duplicates', query: {'name': name, ...location.toJson()}),
        (j) => DuplicateCandidate(
          facility: Facility.fromJson(j['facility'] as _Json),
          distanceMeters: (j['distanceMeters'] as num).toDouble(),
          reason: j['reason'] as String? ?? 'Possible duplicate',
        ),
      );

  @override
  Future<FacilityApplication> saveDraft(FacilityApplication draft) async =>
      FacilityApplication.fromJson(await _api.post('/facilities/applications/draft', body: draft.toJson()) as _Json);

  @override
  Future<UploadedDocument> uploadDocument(FacilityDocType type, String fileName) async =>
      // Real upload: request a pre-signed S3 URL, PUT the file, then confirm.
      UploadedDocument.fromJson(await _api.post('/facilities/applications/documents', body: {'type': type.name, 'fileName': fileName}) as _Json);

  @override
  Future<FacilityApplication> submit(FacilityApplication application) async => FacilityApplication.fromJson(
      await _api.post('/facilities/applications', idempotencyKey: 'fapp_${application.id}', body: application.toJson()) as _Json);

  @override
  Future<ChangeRequest> requestListingChange(FacilityApplication changes, String summary) async {
    final c = await _api.post('/facilities/me/change-requests', body: {'summary': summary, 'changes': changes.toJson()}) as _Json;
    return ChangeRequest(
      id: c['id'] as String,
      summary: c['summary'] as String,
      submittedAt: DateTime.parse(c['submittedAt'] as String),
      status: ApplicationStatus.fromString(c['status'] as String?),
    );
  }

  @override
  Future<List<FacilityReview>> reviews() async => _list(
        await _api.get('/facilities/me/reviews'),
        (j) => FacilityReview(
          author: j['author'] as String,
          stars: j['stars'] as int,
          text: j['text'] as String? ?? '',
          date: DateTime.parse(j['date'] as String),
          reply: j['reply'] as String?,
        ),
      );

  @override
  Future<void> replyToReview(int index, String reply) => _api.post('/facilities/me/reviews/$index/reply', body: {'reply': reply});

  @override
  List<FacilityPlan> get plans => MockFacilityPlans.plans;

  @override
  Future<FacilitySubscription> subscribe(String planId, PaymentMethod method) async {
    final j = await _api.post('/subscriptions', idempotencyKey: 'sub_${planId}_${DateTime.now().millisecondsSinceEpoch ~/ 60000}', body: {'planId': planId, 'method': method.name}) as _Json;
    return FacilitySubscription(planId: j['planId'] as String, renewsAt: DateTime.parse(j['renewsAt'] as String), active: j['active'] as bool);
  }

  @override
  Future<FacilityApplication> simulateReview(ApplicationStatus decision) =>
      throw ApiException('Review decisions are made by verification officers in the admin dashboard.');
}

/// Plan catalogue shown before the pricing endpoint is available.
class MockFacilityPlans {
  static List<FacilityPlan> get plans => MockFacilityOwnerRepository().plans;
}
