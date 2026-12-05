import 'package:geolocator/geolocator.dart';

import '../../data/mock/mock_data.dart';
import '../utils/geo.dart';

enum LocationPermissionResult { granted, denied, serviceOff }

class LocationFix {
  const LocationFix(this.point, this.label, {this.isManual = false});
  final LatLngPoint point;
  final String label;
  final bool isManual;
}

abstract interface class LocationService {
  Future<LocationPermissionResult> requestPermission();
  Future<LocationFix> current();
}

/// Uses the device GPS. Falls back gracefully when permission is denied;
/// the UI then offers manual address / pin drop (GEO-1).
class DeviceLocationService implements LocationService {
  @override
  Future<LocationPermissionResult> requestPermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return LocationPermissionResult.serviceOff;
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    return (p == LocationPermission.always || p == LocationPermission.whileInUse)
        ? LocationPermissionResult.granted
        : LocationPermissionResult.denied;
  }

  @override
  Future<LocationFix> current() async {
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 8)),
    );
    return LocationFix(LatLngPoint(pos.latitude, pos.longitude), 'Current location');
  }
}

/// Demo location: always Yaba, Lagos, so the demo data is nearby.
class MockLocationService implements LocationService {
  @override
  Future<LocationPermissionResult> requestPermission() async => LocationPermissionResult.granted;

  @override
  Future<LocationFix> current() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return const LocationFix(MockData.origin, 'Yaba, Lagos');
  }
}
