import '../core/config/app_config.dart';
import '../core/network/api_client.dart';
import '../core/services/call_service.dart';
import '../core/services/location_service.dart';
import '../data/mock/mock_facility_owner_repository.dart';
import '../data/mock/mock_repositories.dart';
import '../data/models/models.dart';
import '../data/remote/api_repositories.dart';
import '../data/repositories/repositories.dart';

/// Composition root. This is the only place that knows whether the app runs
/// on demo data or the real backend – flip [AppConfig.useMockData] with
/// `--dart-define=USE_MOCK=false` to go live.
class AppDependencies {
  AppDependencies._({
    required this.auth,
    required this.facilities,
    required this.doctors,
    required this.appointments,
    required this.consultations,
    required this.prescriptions,
    required this.payments,
    required this.profile,
    required this.practice,
    required this.facilityOwner,
    required this.location,
    required this.calls,
    this.apiClient,
  });

  final AuthRepository auth;
  final FacilityRepository facilities;
  final DoctorRepository doctors;
  final AppointmentRepository appointments;
  final ConsultationRepository consultations;
  final PrescriptionRepository prescriptions;
  final PaymentRepository payments;
  final ProfileRepository profile;
  final PracticeRepository practice;
  final FacilityOwnerRepository facilityOwner;
  final LocationService location;
  final CallService calls;
  final ApiClient? apiClient;

  bool get isDemo => apiClient == null;

  factory AppDependencies.create() => AppConfig.useMockData ? AppDependencies.mock() : AppDependencies.api();

  factory AppDependencies.mock() {
    final doctors = MockDoctorRepository();
    final payments = MockPaymentRepository();
    final prescriptions = MockPrescriptionRepository();
    final facilityOwner = MockFacilityOwnerRepository();
    return AppDependencies._(
      auth: MockAuthRepository(onNewUser: (role) {
        if (role == UserRole.facility) facilityOwner.resetForNewUser();
      }),
      facilityOwner: facilityOwner,
      facilities: MockFacilityRepository(),
      doctors: doctors,
      appointments: MockAppointmentRepository(doctors, payments),
      consultations: MockConsultationRepository(),
      prescriptions: prescriptions,
      payments: payments,
      profile: MockProfileRepository(),
      practice: MockPracticeRepository(prescriptions),
      location: MockLocationService(),
      calls: MockCallService(),
    );
  }

  factory AppDependencies.api() {
    final api = ApiClient();
    return AppDependencies._(
      apiClient: api,
      auth: ApiAuthRepository(api),
      facilities: ApiFacilityRepository(api),
      doctors: ApiDoctorRepository(api),
      appointments: ApiAppointmentRepository(api),
      consultations: ApiConsultationRepository(api),
      prescriptions: ApiPrescriptionRepository(api),
      payments: ApiPaymentRepository(api),
      profile: ApiProfileRepository(api),
      practice: ApiPracticeRepository(api),
      facilityOwner: ApiFacilityOwnerRepository(api),
      location: DeviceLocationService(),
      // Replace with the chosen WebRTC provider's implementation.
      calls: MockCallService(),
    );
  }
}
