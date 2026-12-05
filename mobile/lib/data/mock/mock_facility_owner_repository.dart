import 'dart:math' as math;

import '../../core/network/api_client.dart';
import '../../core/utils/geo.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import 'mock_data.dart';

/// Demo facility-representative backend. Starts as the approved owner of
/// Greenleaf Pharmacy; a brand-new account starts with no application so the
/// full onboarding flow can be tried. Approving a new listing publishes it to
/// the shared demo map, so it appears in patients' Nearby search.
class MockFacilityOwnerRepository implements FacilityOwnerRepository {
  MockFacilityOwnerRepository() {
    _seedApproved();
  }

  FacilityApplication? _application;
  Facility? _facility;
  FacilitySubscription? _subscription;
  final List<ChangeRequest> _changes = [];
  final List<FacilityReview> _reviews = [
    FacilityReview(author: 'Amaka O.', stars: 5, text: 'Open late and the pharmacist explained my prescription clearly.', date: DateTime.now().subtract(const Duration(days: 2))),
    FacilityReview(author: 'Tunde A.', stars: 4, text: 'Had everything on my CareNear prescription. Queue was a bit long.', date: DateTime.now().subtract(const Duration(days: 6)), reply: 'Thank you Tunde – we have added a second till for evenings.'),
    FacilityReview(author: 'Kemi B.', stars: 5, text: 'Free blood pressure check, very friendly.', date: DateTime.now().subtract(const Duration(days: 13))),
    FacilityReview(author: 'Femi O.', stars: 3, text: 'Hours on the app said 11pm but they were closing at 10:30.', date: DateTime.now().subtract(const Duration(days: 20))),
  ];

  Future<void> _delay([int ms = 450]) => Future.delayed(Duration(milliseconds: ms));
  String _id(String p) => '${p}_${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';

  void _seedApproved() {
    final f = MockData.facilities.firstWhere((f) => f.id == 'fac_greenlife');
    _facility = f;
    _subscription = FacilitySubscription(planId: 'growth', renewsAt: DateTime.now().add(const Duration(days: 19)), active: true);
    final submitted = DateTime.now().subtract(const Duration(days: 40));
    _application = FacilityApplication(
      id: 'app_greenleaf',
      kind: ApplicationKind.claim,
      status: ApplicationStatus.approved,
      name: f.name,
      category: f.category,
      address: f.address,
      landmark: f.landmark,
      location: f.location,
      phone: f.phone,
      email: MockData.facilityUser.email,
      licenceNumber: f.licenceNumber,
      services: f.services,
      hours: f.hours,
      is24h: f.is24h,
      paymentMethods: f.paymentMethods,
      claimedFacilityId: f.id,
      submittedAt: submitted,
      documents: [
        for (final t in FacilityDocType.requiredFor(f.category, claim: true))
          UploadedDocument(type: t, fileName: '${t.name}.pdf', uploadedAt: submitted),
      ],
      history: [
        ApplicationEvent(ApplicationStatus.submitted, submitted),
        ApplicationEvent(ApplicationStatus.underReview, submitted.add(const Duration(hours: 3))),
        ApplicationEvent(ApplicationStatus.approved, submitted.add(const Duration(hours: 41)), 'PCN premises licence verified.'),
      ],
    );
    _changes
      ..clear()
      ..add(ChangeRequest(id: 'chg_1', summary: 'Sunday hours: 10am – 6pm', submittedAt: DateTime.now().subtract(const Duration(hours: 5)), status: ApplicationStatus.underReview));
  }

  /// Called when a brand-new facility account signs up in the demo.
  void resetForNewUser() {
    _application = null;
    _facility = null;
    _subscription = null;
    _changes.clear();
  }

  ListingStats _stats() {
    final rnd = math.Random(7);
    final daily = List.generate(14, (i) => 40 + rnd.nextInt(45) + i * 3);
    final views = daily.fold(0, (a, b) => a + b);
    return ListingStats(
      views: views,
      calls: (views * .08).round(),
      directions: (views * .21).round(),
      saves: (views * .05).round(),
      dailyViews: daily,
      prescriptionHandoffs: 37,
      searchAppearances: views * 6,
    );
  }

  @override
  Future<FacilityWorkspace> workspace() async {
    await _delay(350);
    final live = _facility != null && _application?.status == ApplicationStatus.approved;
    return FacilityWorkspace(
      application: _application,
      facility: live ? _facility : null,
      stats: live ? _stats() : null,
      subscription: _subscription,
      changeRequests: [..._changes],
      openReports: live ? 1 : 0,
    );
  }

  @override
  Future<List<Facility>> searchClaimable(String query) async {
    await _delay(300);
    final q = query.trim().toLowerCase();
    return MockData.facilities
        .where((f) => f.verification != VerificationStatus.suspended)
        .where((f) => q.isEmpty || '${f.name} ${f.address}'.toLowerCase().contains(q))
        .take(8)
        .toList();
  }

  @override
  Future<List<DuplicateCandidate>> findDuplicates(String name, LatLngPoint location) async {
    await _delay(400);
    final words = name.toLowerCase().split(RegExp(r'\s+')).where((w) => w.length > 3 && !{'pharmacy', 'clinic', 'hospital'}.contains(w)).toSet();
    final out = <DuplicateCandidate>[];
    for (final f in MockData.facilities) {
      final d = Geo.haversineMeters(location, f.location);
      final nameHit = words.any(f.name.toLowerCase().contains);
      if (nameHit && d < 3000) {
        out.add(DuplicateCandidate(facility: f, distanceMeters: d, reason: 'Similar name ${Geo.walkMinutes(d)} min away'));
      } else if (d < 40) {
        out.add(DuplicateCandidate(facility: f, distanceMeters: d, reason: 'Another listing at the same spot'));
      }
    }
    return out;
  }

  @override
  Future<FacilityApplication> saveDraft(FacilityApplication draft) async {
    await _delay(250);
    if (_application?.status == ApplicationStatus.approved) return draft;
    _application = draft.copyWith(status: draft.status == ApplicationStatus.returned ? ApplicationStatus.returned : ApplicationStatus.draft);
    return _application!;
  }

  @override
  Future<UploadedDocument> uploadDocument(FacilityDocType type, String fileName) async {
    await _delay(700);
    return UploadedDocument(type: type, fileName: fileName, uploadedAt: DateTime.now());
  }

  @override
  Future<FacilityApplication> submit(FacilityApplication application) async {
    await _delay(900);
    if (application.missingDocuments.isNotEmpty) {
      throw ApiException('Upload all required documents: ${application.missingDocuments.map((d) => d.label).join(', ')}.');
    }
    final now = DateTime.now();
    _application = application.copyWith(
      status: ApplicationStatus.underReview,
      submittedAt: now,
      reviewerNote: '',
      history: [
        ...application.history,
        ApplicationEvent(ApplicationStatus.submitted, now),
        ApplicationEvent(ApplicationStatus.underReview, now.add(const Duration(seconds: 1)), 'Assigned to a verification officer'),
      ],
    );
    return _application!;
  }

  @override
  Future<FacilityApplication> simulateReview(ApplicationStatus decision) async {
    await _delay(600);
    final app = _application;
    if (app == null) throw ApiException('Nothing to review yet.');
    final note = switch (decision) {
      ApplicationStatus.returned => 'The premises licence photo is blurry. Please upload a clearer copy and confirm your Sunday hours.',
      ApplicationStatus.rejected => 'The licence number does not match the regulator register.',
      _ => 'All documents verified against the regulator register.',
    };
    _application = app.copyWith(
      status: decision,
      reviewerNote: note,
      history: [...app.history, ApplicationEvent(decision, DateTime.now(), note)],
    );
    if (decision == ApplicationStatus.approved) _publish(_application!);
    return _application!;
  }

  void _publish(FacilityApplication a) {
    if (a.kind == ApplicationKind.claim && a.claimedFacilityId != null) {
      _facility = MockData.facilities.firstWhere((f) => f.id == a.claimedFacilityId);
      return;
    }
    final f = Facility(
      id: 'fac_${a.id}',
      name: a.name,
      category: a.category,
      location: a.location,
      address: a.address,
      landmark: a.landmark,
      phone: a.phone,
      services: a.services,
      rating: 0,
      reviewCount: 0,
      verification: VerificationStatus.verified,
      lastVerified: DateTime.now(),
      hours: a.hours,
      is24h: a.is24h,
      isEmergencyCapable: a.isEmergencyCapable,
      paymentMethods: a.paymentMethods,
      licenceNumber: a.licenceNumber,
    );
    MockData.facilities.add(f);
    _facility = f;
  }

  @override
  Future<ChangeRequest> requestListingChange(FacilityApplication changes, String summary) async {
    await _delay(600);
    final c = ChangeRequest(id: _id('chg'), summary: summary, submittedAt: DateTime.now(), status: ApplicationStatus.underReview);
    _changes.insert(0, c);
    return c;
  }

  @override
  Future<List<FacilityReview>> reviews() async {
    await _delay(300);
    return _facility == null ? [] : [..._reviews];
  }

  @override
  Future<void> replyToReview(int index, String reply) async {
    await _delay(400);
    final r = _reviews[index];
    _reviews[index] = FacilityReview(author: r.author, stars: r.stars, text: r.text, date: r.date, reply: reply);
  }

  @override
  List<FacilityPlan> get plans => const [
        FacilityPlan(id: 'basic', name: 'Basic', pricePerMonth: 0, features: ['Free verified listing', 'Edit hours and services', 'Patient reviews']),
        FacilityPlan(
          id: 'growth',
          name: 'Growth',
          pricePerMonth: 15000,
          highlight: true,
          features: ['Everything in Basic', 'Listing analytics: views, calls, directions', 'Photo gallery and service menu', 'Reply to reviews', 'Prescription hand-off insights'],
        ),
        FacilityPlan(
          id: 'premium',
          name: 'Premium',
          pricePerMonth: 40000,
          features: ['Everything in Growth', 'Multi-branch management', 'Labelled "Featured" placement in Discover', 'Pharmacy stock updates (Phase 3)', 'Priority support'],
        ),
      ];

  @override
  Future<FacilitySubscription> subscribe(String planId, PaymentMethod method) async {
    await _delay(1100);
    _subscription = FacilitySubscription(planId: planId, renewsAt: DateTime.now().add(const Duration(days: 30)), active: true);
    return _subscription!;
  }
}
