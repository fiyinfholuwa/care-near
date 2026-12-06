import 'package:flutter/foundation.dart';

import '../../../core/utils/geo.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/repositories.dart';

/// Wizard steps for PRD §5.5 Method A (and the claim flow).
enum OnboardingStep {
  start('How do you want to join?'),
  basics('About your facility'),
  location('Where patients find you'),
  services('Services & opening hours'),
  documents('Licences & documents'),
  review('Review & submit');

  const OnboardingStep(this.title);
  final String title;
}

/// Holds the application being built and autosaves between steps.
class OnboardingController extends ChangeNotifier {
  OnboardingController(this._repo, this._origin, {this.initialKind});

  final FacilityOwnerRepository _repo;
  final LatLngPoint _origin;
  /// Preselected path from the overview (new listing vs claim).
  final ApplicationKind? initialKind;

  late FacilityApplication app = _blank(ApplicationKind.newListing);
  OnboardingStep step = OnboardingStep.start;
  bool loading = true;
  bool kindChosen = false;
  bool consent = false;
  bool resumed = false;

  /// Facility picked in the claim search (start step).
  Facility? claimTarget;

  bool get isClaim => app.kind == ApplicationKind.claim;
  int get index => step.index;
  int get stepCount => OnboardingStep.values.length;

  FacilityApplication _blank(ApplicationKind kind) => FacilityApplication(
        id: 'app_${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}',
        kind: kind,
        status: ApplicationStatus.draft,
        name: '',
        category: FacilityCategory.pharmacy,
        address: '',
        location: _origin,
        phone: '',
        hours: [for (var d = 1; d <= 6; d++) DayHours(d, 8 * 60, 20 * 60)],
        paymentMethods: const ['Cash', 'Transfer'],
      );

  Future<void> init() async {
    try {
      final existing = (await _repo.workspace()).application;
      const resumable = {ApplicationStatus.draft, ApplicationStatus.returned, ApplicationStatus.rejected};
      if (existing != null && resumable.contains(existing.status)) {
        app = existing;
        kindChosen = true;
        resumed = true;
        step = OnboardingStep.basics;
      } else if (initialKind == ApplicationKind.newListing) {
        chooseNew();
      } else if (initialKind == ApplicationKind.claim) {
        app = _blank(ApplicationKind.claim);
      }
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void update(FacilityApplication Function(FacilityApplication a) change) {
    app = change(app);
    notifyListeners();
  }

  void chooseNew() {
    if (isClaim || !kindChosen) app = _blank(ApplicationKind.newListing);
    claimTarget = null;
    kindChosen = true;
    notifyListeners();
  }

  void chooseClaimMode() {
    if (!isClaim) app = _blank(ApplicationKind.claim);
    kindChosen = false;
    notifyListeners();
  }

  /// Claim an existing listing: prefill everything we already know.
  void claim(Facility f) {
    claimTarget = f;
    kindChosen = true;
    app = FacilityApplication(
      id: app.id,
      kind: ApplicationKind.claim,
      status: ApplicationStatus.draft,
      name: f.name,
      category: f.category,
      address: f.address,
      landmark: f.landmark,
      location: f.location,
      phone: f.phone,
      licenceNumber: f.licenceNumber,
      services: f.services,
      hours: f.hours,
      is24h: f.is24h,
      isEmergencyCapable: f.isEmergencyCapable,
      paymentMethods: f.paymentMethods,
      claimedFacilityId: f.id,
    );
    notifyListeners();
  }

  void setConsent(bool v) {
    consent = v;
    notifyListeners();
  }

  void goTo(OnboardingStep s) {
    step = s;
    notifyListeners();
  }

  /// Whether the current step has what it needs to continue.
  String? get blocker => switch (step) {
        OnboardingStep.start => !kindChosen ? (isClaim ? 'Pick your listing to claim' : 'Choose an option') : null,
        OnboardingStep.basics => app.name.trim().length < 3
            ? 'Add your facility name'
            : app.phone.replaceAll(RegExp(r'\D'), '').length < 10
                ? 'Add a phone number patients can call'
                : null,
        OnboardingStep.location => app.address.trim().length < 5 ? 'Add the street address' : null,
        OnboardingStep.services => app.services.isEmpty
            ? 'Pick at least one service'
            : (!app.is24h && app.hours.isEmpty)
                ? 'Add your opening hours'
                : null,
        OnboardingStep.documents => app.missingDocuments.isNotEmpty ? '${app.missingDocuments.length} document(s) still needed' : null,
        OnboardingStep.review => consent ? null : 'Confirm you are authorised',
      };

  /// Autosave quietly; a failed draft save never blocks the user.
  Future<void> save() async {
    try {
      app = await _repo.saveDraft(app);
    } catch (_) {}
  }

  Future<void> next() async {
    await save();
    if (step.index < stepCount - 1) goTo(OnboardingStep.values[step.index + 1]);
  }

  void back() {
    if (step.index > 0) goTo(OnboardingStep.values[step.index - 1]);
  }

  Future<List<DuplicateCandidate>> duplicates() => _repo.findDuplicates(app.name, app.location);

  Future<FacilityApplication> submit() async {
    app = await _repo.submit(app);
    notifyListeners();
    return app;
  }

  Future<UploadedDocument> upload(FacilityDocType type, String fileName) async {
    final doc = await _repo.uploadDocument(type, fileName);
    app = app.copyWith(documents: [...app.documents.where((d) => d.type != type), doc]);
    notifyListeners();
    return doc;
  }

  Future<List<Facility>> searchClaimable(String q) => _repo.searchClaimable(q);
}
