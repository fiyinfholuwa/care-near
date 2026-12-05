import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/models/models.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/onboarding_screen.dart';
import '../features/auth/otp_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/splash_screen.dart';
import '../features/doctor/consult/doctor_consult_screen.dart';
import '../features/doctor/consult/prescription_builder_screen.dart';
import '../features/doctor/dashboard/doctor_dashboard_screen.dart';
import '../features/doctor/earnings/doctor_earnings_screen.dart';
import '../features/doctor/patients/doctor_patients_screen.dart';
import '../features/doctor/profile/doctor_profile_screen.dart';
import '../features/doctor/schedule/availability_screen.dart';
import '../features/doctor/schedule/doctor_schedule_screen.dart';
import '../features/facility/account/facility_account_screen.dart';
import '../features/facility/listing/facility_listing_screen.dart';
import '../features/facility/onboarding/facility_onboarding_screen.dart';
import '../features/facility/overview/facility_overview_screen.dart';
import '../features/facility/plans/facility_plans_screen.dart';
import '../features/facility/reviews/facility_reviews_screen.dart';
import '../features/patient/appointments/appointments_screen.dart';
import '../features/patient/consult/consult_room_screen.dart';
import '../features/patient/consult/consult_summary_screen.dart';
import '../features/patient/consult/consultations_screen.dart';
import '../features/patient/consult/payment_screen.dart';
import '../features/patient/consult/triage_screen.dart';
import '../features/patient/consult/waiting_room_screen.dart';
import '../features/patient/doctors/book_appointment_screen.dart';
import '../features/patient/doctors/doctor_profile_screen.dart';
import '../features/patient/doctors/doctors_screen.dart';
import '../features/patient/emergency/emergency_screen.dart';
import '../features/patient/home/home_screen.dart';
import '../features/patient/nearby/facility_detail_screen.dart';
import '../features/patient/nearby/nearby_screen.dart';
import '../features/patient/nearby/report_screen.dart';
import '../features/patient/prescriptions/prescription_detail_screen.dart';
import '../features/patient/prescriptions/prescriptions_screen.dart';
import '../features/patient/profile/family_screen.dart';
import '../features/patient/profile/notifications_screen.dart';
import '../features/patient/profile/profile_screen.dart';
import '../features/patient/profile/records_screen.dart';
import '../features/patient/profile/wallet_screen.dart';
import 'session_controller.dart';
import 'shell.dart';

class Routes {
  Routes._();
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const otp = '/otp';
  static const register = '/register';

  // Patient tabs
  static const home = '/home';
  static const nearby = '/nearby';
  static const consults = '/consults';
  static const appointments = '/appointments';
  static const profile = '/profile';

  // Patient flows
  static const emergency = '/emergency';
  static String facility(String id) => '/facility/$id';
  static String report(String id) => '/facility/$id/report';
  static const doctors = '/doctors';
  static String doctor(String id) => '/doctors/$id';
  static String book(String id) => '/doctors/$id/book';
  static const triage = '/consult/new';
  static const payment = '/consult/pay';
  static const waiting = '/consult/waiting';
  static String room(String id) => '/consult/room/$id';
  static String summary(String id) => '/consult/summary/$id';
  static const prescriptions = '/prescriptions';
  static String prescription(String id) => '/prescriptions/$id';
  static const records = '/records';
  static const wallet = '/wallet';
  static const family = '/family';
  static const notifications = '/notifications';

  // Doctor
  static const drHome = '/dr';
  static const drSchedule = '/dr/schedule';
  static const drPatients = '/dr/patients';
  static const drEarnings = '/dr/earnings';
  static const drProfile = '/dr/profile';
  static const drAvailability = '/dr/availability';
  static String drConsult(String id) => '/dr/consult/$id';
  static String drPrescribe(String id) => '/dr/consult/$id/prescribe';

  // Facility representatives
  static const facHome = '/fac';
  static const facListing = '/fac/listing';
  static const facReviews = '/fac/reviews';
  static const facAccount = '/fac/account';
  static const facOnboarding = '/fac/onboarding';
  static const facPlans = '/fac/plans';
}

bool _inArea(String loc, String prefix) => loc == prefix || loc.startsWith('$prefix/');

final _rootKey = GlobalKey<NavigatorState>();

GoRouter buildRouter(SessionController session) {
  const publicRoutes = {Routes.splash, Routes.onboarding, Routes.login, Routes.otp};

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.splash,
    refreshListenable: session,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (!session.initialised) return loc == Routes.splash ? null : Routes.splash;
      if (session.needsRegistration) return loc == Routes.register ? null : Routes.register;
      if (!session.isSignedIn) {
        if (loc == Routes.splash) return session.seenOnboarding ? Routes.login : Routes.onboarding;
        return publicRoutes.contains(loc) ? null : Routes.login;
      }
      final role = session.user!.role;
      final home = switch (role) {
        UserRole.doctor => Routes.drHome,
        UserRole.facility => Routes.facHome,
        UserRole.patient => Routes.home,
      };
      if (publicRoutes.contains(loc) || loc == Routes.register) return home;
      // Keep each role inside its own area.
      final inDoctor = _inArea(loc, '/dr');
      final inFacility = _inArea(loc, '/fac');
      return switch (role) {
        UserRole.doctor => inDoctor ? null : home,
        UserRole.facility => inFacility ? null : home,
        UserRole.patient => (inDoctor || inFacility) ? home : null,
      };
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.onboarding, builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.otp, builder: (_, _) => const OtpScreen()),
      GoRoute(path: Routes.register, builder: (_, _) => const RegisterScreen()),

      // ---------------------------------------------------------- Patient
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell, destinations: patientDestinations),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.nearby, builder: (_, s) => NearbyScreen(initialCategory: s.extra as FacilityCategory?))]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.consults, builder: (_, _) => const ConsultationsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.appointments, builder: (_, _) => const AppointmentsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.profile, builder: (_, _) => const ProfileScreen())]),
        ],
      ),
      GoRoute(path: Routes.emergency, parentNavigatorKey: _rootKey, builder: (_, s) => EmergencyScreen(guidance: s.extra as List<String>?)),
      GoRoute(
        path: '/facility/:id',
        parentNavigatorKey: _rootKey,
        builder: (_, s) => FacilityDetailScreen(facilityId: s.pathParameters['id']!, nearby: s.extra as NearbyFacility?),
        routes: [
          GoRoute(path: 'report', builder: (_, s) => ReportScreen(facilityId: s.pathParameters['id']!, facilityName: s.extra as String?)),
        ],
      ),
      GoRoute(
        path: Routes.doctors,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => DoctorsScreen(initialSpecialty: s.extra as String?),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, s) => DoctorProfileScreen(doctorId: s.pathParameters['id']!),
            routes: [GoRoute(path: 'book', builder: (_, s) => BookAppointmentScreen(doctorId: s.pathParameters['id']!))],
          ),
        ],
      ),
      GoRoute(path: Routes.triage, parentNavigatorKey: _rootKey, builder: (_, _) => const TriageScreen()),
      GoRoute(path: Routes.payment, parentNavigatorKey: _rootKey, builder: (_, s) => PaymentScreen(draft: s.extra! as ConsultDraft)),
      GoRoute(path: Routes.waiting, parentNavigatorKey: _rootKey, builder: (_, s) => WaitingRoomScreen(draft: s.extra! as ConsultDraft)),
      GoRoute(path: '/consult/room/:id', parentNavigatorKey: _rootKey, builder: (_, s) => ConsultRoomScreen(consultationId: s.pathParameters['id']!)),
      GoRoute(path: '/consult/summary/:id', parentNavigatorKey: _rootKey, builder: (_, s) => ConsultSummaryScreen(consultationId: s.pathParameters['id']!)),
      GoRoute(
        path: Routes.prescriptions,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const PrescriptionsScreen(),
        routes: [GoRoute(path: ':id', builder: (_, s) => PrescriptionDetailScreen(prescriptionId: s.pathParameters['id']!))],
      ),
      GoRoute(path: Routes.records, parentNavigatorKey: _rootKey, builder: (_, _) => const RecordsScreen()),
      GoRoute(path: Routes.wallet, parentNavigatorKey: _rootKey, builder: (_, _) => const WalletScreen()),
      GoRoute(path: Routes.family, parentNavigatorKey: _rootKey, builder: (_, _) => const FamilyScreen()),
      GoRoute(path: Routes.notifications, parentNavigatorKey: _rootKey, builder: (_, _) => const NotificationsScreen()),

      // ---------------------------------------------------------- Doctor
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell, destinations: doctorDestinations),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: Routes.drHome, builder: (_, _) => const DoctorDashboardScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.drSchedule, builder: (_, _) => const DoctorScheduleScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.drPatients, builder: (_, _) => const DoctorPatientsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.drEarnings, builder: (_, _) => const DoctorEarningsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.drProfile, builder: (_, _) => const DoctorProfileTabScreen())]),
        ],
      ),
      GoRoute(path: Routes.drAvailability, parentNavigatorKey: _rootKey, builder: (_, _) => const AvailabilityScreen()),
      // ---------------------------------------------------------- Facility
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell, destinations: facilityDestinations),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: Routes.facHome, builder: (_, _) => const FacilityOverviewScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.facListing, builder: (_, _) => const FacilityListingScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.facReviews, builder: (_, _) => const FacilityReviewsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.facAccount, builder: (_, _) => const FacilityAccountScreen())]),
        ],
      ),
      GoRoute(
        path: Routes.facOnboarding,
        parentNavigatorKey: _rootKey,
        builder: (_, s) => FacilityOnboardingScreen(initialKind: s.extra as ApplicationKind?),
      ),
      GoRoute(path: Routes.facPlans, parentNavigatorKey: _rootKey, builder: (_, _) => const FacilityPlansScreen()),
      GoRoute(
        path: '/dr/consult/:id',
        parentNavigatorKey: _rootKey,
        builder: (_, s) => DoctorConsultScreen(consultationId: s.pathParameters['id']!, request: s.extra as ConsultRequest?),
        routes: [
          GoRoute(path: 'prescribe', builder: (_, s) => PrescriptionBuilderScreen(consultationId: s.pathParameters['id']!)),
        ],
      ),
    ],
  );
}
