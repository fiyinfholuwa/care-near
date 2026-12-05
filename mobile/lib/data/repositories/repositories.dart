/// Repository contracts. UI code depends only on these interfaces; the
/// concrete implementation (mock or HTTP) is chosen in `di/app_dependencies.dart`.
library;

import '../../core/utils/geo.dart';
import '../models/models.dart';

abstract interface class AuthRepository {
  Future<void> requestOtp(String phone);
  Future<AuthSession> verifyOtp({required String phone, required String code, required UserRole role});
  Future<AppUser> completeRegistration(RegistrationData data);
  Future<void> logout();
}

abstract interface class FacilityRepository {
  /// GEO-S1: nearby search; auto-expands radius when fewer than 3 results.
  Future<NearbyResult> nearby(NearbyQuery query);
  Future<Facility> getById(String id);

  /// GEO-S2: nearest emergency-capable facilities, closest first.
  Future<List<NearbyFacility>> nearestEmergency(LatLngPoint origin, {int limit = 3});

  /// PT-S3: the 5 nearest open pharmacies for a prescription.
  Future<List<NearbyFacility>> nearestOpenPharmacies(LatLngPoint origin, {int limit = 5});

  /// GEO-S3 / GEO-11: crowdsourced corrections go to the admin queue.
  Future<void> report(FacilityReport report);

  Future<List<Facility>> saved();
  Future<void> toggleSaved(String facilityId);
  Future<Set<String>> savedIds();

  /// Geocode a typed address when location permission is denied (GEO-1).
  Future<List<PlaceSuggestion>> searchPlaces(String text);
}

class PlaceSuggestion {
  const PlaceSuggestion(this.title, this.subtitle, this.point);
  final String title;
  final String subtitle;
  final LatLngPoint point;
}

abstract interface class DoctorRepository {
  Future<List<Doctor>> list(DoctorFilter filter);
  Future<Doctor> getById(String id);
  Future<List<Review>> reviews(String doctorId);
  Future<List<TimeSlot>> slots(String doctorId, DateTime day);
  Future<List<String>> specialties();
}

abstract interface class AppointmentRepository {
  Future<List<Appointment>> list();

  /// Reserves the slot, takes payment and confirms. Throws when the slot was
  /// taken in the meantime (double-booking prevention, PRD §5.3).
  Future<Appointment> book({
    required String doctorId,
    required TimeSlot slot,
    required ConsultChannel channel,
    required String reason,
    required PaymentMethod method,
  });
  Future<Appointment> reschedule(String appointmentId, TimeSlot slot);
  Future<void> cancel(String appointmentId);
}

abstract interface class ConsultationRepository {
  List<Symptom> get symptoms;

  /// PT-S1: red-flag evaluation happens before payment.
  Future<TriageResult> triage(TriageRequest request);

  /// Creates an instant request after payment and returns the waiting-room stream.
  Stream<QueueStatus> requestInstant({
    required TriageRequest triage,
    required ConsultChannel channel,
    required String paymentReference,
  });

  Future<Consultation> getById(String id);
  Future<List<Consultation>> history();

  Stream<List<ChatMessage>> messages(String consultationId);
  Future<void> sendMessage(String consultationId, String text, {MessageKind kind = MessageKind.text});

  /// PT-S2: interrupted consults are never marked completed automatically.
  Future<Consultation> markInterrupted(String consultationId, {required bool movedToChat});
  Future<Consultation> complete(String consultationId);
  Future<void> rate(String consultationId, int stars, String comment);

  int get instantConsultFee;
}

abstract interface class PrescriptionRepository {
  Future<List<Prescription>> list();
  Future<Prescription> getById(String id);
}

abstract interface class PaymentRepository {
  Future<Wallet> wallet();

  /// The client never treats itself as the source of truth for payment
  /// success: the server verifies, and [idempotencyKey] prevents duplicates.
  Future<PaymentResult> pay({
    required int amount,
    required PaymentMethod method,
    required String purpose,
    required String idempotencyKey,
  });
  Future<Wallet> topUp(int amount, PaymentMethod method);
  List<SubscriptionPlan> get plans;
}

abstract interface class ProfileRepository {
  Future<HealthProfile> healthProfile();
  Future<List<FamilyMember>> family();
  Future<FamilyMember> addFamilyMember(String name, String relation, int age);
  Future<List<EmergencyContact>> emergencyContacts();

  /// GEO-S2: share live location with the emergency contact.
  Future<String> shareLiveLocation(LatLngPoint point);
  Future<List<AppNotification>> notifications();
  List<HealthTip> get healthTips;
}

/// Doctor-side operations.
abstract interface class PracticeRepository {
  Future<DoctorPracticeProfile> profile();
  Future<DoctorPracticeProfile> setOnline(bool online);

  /// DR-S1: incoming instant requests while online.
  Stream<ConsultRequest> incomingRequests();
  Future<String> accept(String requestId);
  Future<void> decline(String requestId);

  Future<PatientChart> chartForConsultation(String consultationId);
  Future<List<Appointment>> schedule(DateTime day);
  Future<List<AvailabilityBlock>> availability();
  Future<void> saveAvailability(List<AvailabilityBlock> blocks, int slotMinutes);
  Future<List<PatientSummary>> patients();

  Future<List<Drug>> searchDrugs(String query);

  /// DR-S2: allergy and interaction checks against the patient chart.
  List<SafetyWarning> checkDrug(Drug drug, PatientChart chart);

  /// DR-S2: signed, time-stamped and delivered to the patient.
  Future<Prescription> issuePrescription({
    required String consultationId,
    required List<PrescriptionItem> items,
    required SoapNote note,
    String? diagnosis,
    List<String> acknowledgedWarnings,
  });

  /// DR-11: send nearest emergency facility to the patient.
  Future<void> escalateRedFlag(String consultationId);

  Future<EarningsSummary> earnings();
  Future<Payout> requestPayout(int amount);
}

/// Facility representatives: onboarding (PRD §5.5 Method A), claiming an
/// existing listing, managing the live listing and subscriptions (HN-005).
abstract interface class FacilityOwnerRepository {
  /// Everything the facility home needs; `application` is null before onboarding.
  Future<FacilityWorkspace> workspace();

  /// Existing listings the representative may claim (search by name/area).
  Future<List<Facility>> searchClaimable(String query);

  /// Duplicate detection before a new listing is submitted.
  Future<List<DuplicateCandidate>> findDuplicates(String name, LatLngPoint location);

  /// Saves progress without submitting.
  Future<FacilityApplication> saveDraft(FacilityApplication draft);

  /// Uploads one document and returns the stored reference.
  Future<UploadedDocument> uploadDocument(FacilityDocType type, String fileName);

  /// Submits for admin review (new listing or claim).
  Future<FacilityApplication> submit(FacilityApplication application);

  /// GEO-10: edits to a live listing go to admin approval before publishing.
  Future<ChangeRequest> requestListingChange(FacilityApplication changes, String summary);

  Future<List<FacilityReview>> reviews();
  Future<void> replyToReview(int index, String reply);

  List<FacilityPlan> get plans;

  /// Payment is verified server-side; subscribing never changes verification
  /// status or search ranking (PRD §6.2).
  Future<FacilitySubscription> subscribe(String planId, PaymentMethod method);

  /// Demo only: lets a tester play the verification officer's decision.
  Future<FacilityApplication> simulateReview(ApplicationStatus decision);
}
