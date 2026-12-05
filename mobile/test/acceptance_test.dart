// Acceptance tests for the PRD user stories, run against the demo
// repositories. The same contracts are what the real API must satisfy.

import 'package:carenear/core/utils/geo.dart';
import 'package:carenear/data/drug_safety.dart';
import 'package:carenear/data/mock/mock_data.dart';
import 'package:carenear/data/mock/mock_repositories.dart';
import 'package:carenear/data/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GEO-S1 nearby facilities', () {
    final repo = MockFacilityRepository();

    test('returns walking time, open state and verification for each result', () async {
      final r = await repo.nearby(const NearbyQuery(origin: MockData.origin));
      expect(r.items, isNotEmpty);
      for (final n in r.items) {
        expect(n.facility.verification, isNot(VerificationStatus.suspended));
        if (n.facility.routable) expect(n.walkMinutes, isNotNull);
      }
    });

    test('auto-expands the radius when fewer than 3 results', () async {
      final r = await repo.nearby(const NearbyQuery(origin: MockData.origin, categories: {FacilityCategory.hospital}));
      expect(r.wasExpanded, isTrue);
      expect(r.radiusMinutes, greaterThan(5));
    });

    test('never invents a walk time when routing is unavailable', () async {
      final r = await repo.nearby(const NearbyQuery(origin: MockData.origin, radiusMinutes: 30, categories: {FacilityCategory.pharmacy}));
      final unroutable = r.items.where((n) => !n.facility.routable);
      expect(unroutable.every((n) => n.walkMinutes == null), isTrue);
    });

    test('works from a manually chosen location (permission denied)', () async {
      final r = await repo.nearby(const NearbyQuery(origin: LatLngPoint(6.4281, 3.4219)));
      expect(r.items, isNotEmpty);
    });
  });

  test('GEO-S2 nearest emergency facility is emergency-capable and closest first', () async {
    final list = await MockFacilityRepository().nearestEmergency(MockData.origin);
    expect(list, isNotEmpty);
    expect(list.every((n) => n.facility.isEmergencyCapable), isTrue);
    for (var i = 1; i < list.length; i++) {
      expect(list[i].distanceMeters, greaterThanOrEqualTo(list[i - 1].distanceMeters));
    }
  });

  test('PT-S1 red-flag symptoms are caught before payment', () async {
    final repo = MockConsultationRepository();
    final bySymptom = await repo.triage(const TriageRequest(symptomIds: ['chest_pain'], description: '', durationLabel: 'Today', severity: 8));
    final byText = await repo.triage(const TriageRequest(symptomIds: [], description: "I can't breathe properly", durationLabel: 'Today', severity: 8));
    final ok = await repo.triage(const TriageRequest(symptomIds: ['fever'], description: 'mild fever', durationLabel: 'Today', severity: 3));
    expect(bySymptom.isRedFlag, isTrue);
    expect(bySymptom.guidance, isNotEmpty);
    expect(byText.isRedFlag, isTrue);
    expect(ok.isRedFlag, isFalse);
  });

  test('PT-S3 five nearest pharmacies are open', () async {
    final list = await MockFacilityRepository().nearestOpenPharmacies(MockData.origin);
    expect(list.length, lessThanOrEqualTo(5));
    expect(list.every((n) => n.openState.isOpen && n.facility.category == FacilityCategory.pharmacy), isTrue);
  });

  group('DR-S2 prescribing safety', () {
    final chart = MockData.charts['req_1']!; // penicillin allergy
    test('allergy conflict is blocking', () {
      final w = DrugSafety.check(MockData.drugs.firstWhere((d) => d.name == 'Amoxicillin'), chart);
      expect(w.single.kind, SafetyWarningKind.allergy);
      expect(w.single.blocking, isTrue);
    });
    test('interaction is a non-blocking warning', () {
      final w = DrugSafety.check(MockData.drugs.firstWhere((d) => d.name == 'Ibuprofen'), MockData.charts['req_2']!);
      expect(w.single.kind, SafetyWarningKind.interaction);
      expect(w.single.blocking, isFalse);
    });
  });

  test('DR-S3 earnings show fee, commission and net', () {
    final e = MockData.earningEntries().first;
    expect(e.commission + e.net, e.fee);
  });

  test('HN-003 double booking is prevented', () async {
    final doctors = MockDoctorRepository();
    final repo = MockAppointmentRepository(doctors, MockPaymentRepository());
    final slot = TimeSlot(id: 'doc_bello_x', start: DateTime.now().add(const Duration(days: 1)), isAvailable: true);
    await repo.book(doctorId: 'doc_bello', slot: slot, channel: ConsultChannel.video, reason: 'x', method: PaymentMethod.card);
    expect(
      () => repo.book(doctorId: 'doc_bello', slot: slot, channel: ConsultChannel.video, reason: 'x', method: PaymentMethod.card),
      throwsA(isA<Exception>()),
    );
  });

  test('payments are idempotent', () async {
    final pay = MockPaymentRepository();
    final a = await pay.pay(amount: 5000, method: PaymentMethod.card, purpose: 'x', idempotencyKey: 'k1');
    final b = await pay.pay(amount: 5000, method: PaymentMethod.card, purpose: 'x', idempotencyKey: 'k1');
    expect(a.reference, b.reference);
  });

  test('open-now handles hours that run past midnight', () {
    final f = MockData.facilities.firstWhere((f) => f.id == 'fac_hb_pharm'); // 8am–2am
    final tueAt1am = DateTime(2026, 12, 8, 1, 0); // Tuesday
    expect(f.openStateAt(tueAt1am).isOpen, isTrue);
  });
}
