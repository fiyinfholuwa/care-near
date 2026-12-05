import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';
import '../core/services/location_service.dart';
import '../data/mock/mock_data.dart';
import '../data/models/models.dart';
import '../data/repositories/repositories.dart';

/// Holds who is signed in and where they are. Drives router redirects.
class SessionController extends ChangeNotifier {
  SessionController(this._auth, this._location);

  final AuthRepository _auth;
  final LocationService _location;

  AppUser? _user;
  bool _initialised = false;
  bool _seenOnboarding = false;
  String? _pendingPhone;
  UserRole _pendingRole = UserRole.patient;
  bool _needsRegistration = false;

  LocationFix? _locationFix;
  LocationPermissionResult? _permission;

  AppUser? get user => _user;
  bool get isSignedIn => _user != null && !_needsRegistration;
  bool get needsRegistration => _needsRegistration;
  bool get initialised => _initialised;
  bool get seenOnboarding => _seenOnboarding;
  String? get pendingPhone => _pendingPhone;
  UserRole get pendingRole => _pendingRole;
  bool get isDoctor => _user?.role == UserRole.doctor;
  bool get isFacility => _user?.role == UserRole.facility;

  LocationFix get location => _locationFix ?? const LocationFix(MockData.origin, 'Yaba, Lagos');
  LocationPermissionResult? get permission => _permission;
  bool get hasLocation => _locationFix != null;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _seenOnboarding = prefs.getBool('seen_onboarding') ?? false;
    if (AppConfig.useMockData && AppConfig.demoRole.isNotEmpty) {
      _seenOnboarding = true;
      await demoSignIn(userRoleFromString(AppConfig.demoRole));
    }
    _initialised = true;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _seenOnboarding = true;
    (await SharedPreferences.getInstance()).setBool('seen_onboarding', true);
    notifyListeners();
  }

  Future<void> requestOtp(String phone, UserRole role) async {
    await _auth.requestOtp(phone);
    _pendingPhone = phone;
    _pendingRole = role;
  }

  Future<void> verifyOtp(String code) async {
    final session = await _auth.verifyOtp(phone: _pendingPhone ?? '', code: code, role: _pendingRole);
    _user = session.user;
    _needsRegistration = session.isNewUser;
    notifyListeners();
  }

  Future<void> completeRegistration(RegistrationData data) async {
    _user = await _auth.completeRegistration(data);
    _needsRegistration = false;
    notifyListeners();
  }

  /// Demo shortcut used on the login screen.
  Future<void> demoSignIn(UserRole role) async {
    final phone = switch (role) {
      UserRole.doctor => MockData.doctorUser.phone,
      UserRole.facility => '+2348061231111',
      UserRole.patient => MockData.patientUser.phone,
    };
    await requestOtp(phone, role);
    await verifyOtp(MockData.otpCode);
  }

  Future<void> logout() async {
    await _auth.logout();
    _user = null;
    _needsRegistration = false;
    notifyListeners();
  }

  // ------------------------------------------------------------ Location

  /// GEO-1: request permission; on denial the UI offers manual entry.
  Future<LocationPermissionResult> locate() async {
    _permission = await _location.requestPermission();
    if (_permission == LocationPermissionResult.granted) {
      try {
        _locationFix = await _location.current();
      } catch (_) {
        _permission = LocationPermissionResult.denied;
      }
    }
    notifyListeners();
    return _permission!;
  }

  void setManualLocation(PlaceSuggestion place) {
    _locationFix = LocationFix(place.point, place.title, isManual: true);
    notifyListeners();
  }
}
