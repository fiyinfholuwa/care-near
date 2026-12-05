import 'package:flutter/material.dart';

import '../../core/utils/geo.dart';

/// PRD §6.1 facility categories. Wellness categories are kept separate from
/// medical results (Decision log: separate Wellness tab).
enum FacilityCategory {
  pharmacy('Pharmacy', Icons.local_pharmacy_rounded, Color(0xFF0F766E)),
  hospital('Hospital', Icons.local_hospital_rounded, Color(0xFFDC2626)),
  clinic('Clinic', Icons.medical_services_rounded, Color(0xFF2563EB)),
  lab('Diagnostic lab', Icons.biotech_rounded, Color(0xFF7C3AED)),
  dentist('Dentist', Icons.mood_rounded, Color(0xFF0891B2)),
  eye('Eye clinic', Icons.visibility_rounded, Color(0xFF4F46E5)),
  maternity('Maternity', Icons.child_friendly_rounded, Color(0xFFDB2777)),
  physio('Physiotherapy', Icons.accessibility_new_rounded, Color(0xFF059669)),
  mentalHealth('Mental health', Icons.psychology_rounded, Color(0xFF9333EA)),
  emergency('Emergency', Icons.emergency_rounded, Color(0xFFB91C1C)),
  gym('Gym & fitness', Icons.fitness_center_rounded, Color(0xFFEA580C), isWellness: true),
  spa('Spa & wellness', Icons.spa_rounded, Color(0xFFCA8A04), isWellness: true);

  const FacilityCategory(this.label, this.icon, this.color, {this.isWellness = false});

  final String label;
  final IconData icon;
  final Color color;
  final bool isWellness;

  static FacilityCategory fromString(String v) =>
      FacilityCategory.values.firstWhere((c) => c.name == v, orElse: () => FacilityCategory.clinic);
}

/// PRD §6.4 verification states. Only [verified] shows the badge.
enum VerificationStatus {
  unverified('Unverified'),
  pending('Pending'),
  verified('Verified'),
  suspended('Suspended');

  const VerificationStatus(this.label);
  final String label;

  static VerificationStatus fromString(String? v) =>
      VerificationStatus.values.firstWhere((s) => s.name == v, orElse: () => VerificationStatus.unverified);
}

enum TravelMode { walk, drive }

/// Structured opening hours for one weekday (minutes from midnight).
class DayHours {
  const DayHours(this.weekday, this.openMinute, this.closeMinute);

  /// 1 = Monday … 7 = Sunday ([DateTime.weekday]).
  final int weekday;
  final int openMinute;

  /// May exceed 1440 for hours that run past midnight.
  final int closeMinute;

  factory DayHours.fromJson(Map<String, dynamic> j) =>
      DayHours(j['weekday'] as int, j['open'] as int, j['close'] as int);

  Map<String, dynamic> toJson() => {'weekday': weekday, 'open': openMinute, 'close': closeMinute};
}

class OpenState {
  const OpenState(this.isOpen, {this.closesAtMinute, this.opensAtMinute, this.is24h = false});
  final bool isOpen;
  final int? closesAtMinute;
  final int? opensAtMinute;
  final bool is24h;
}

class Facility {
  const Facility({
    required this.id,
    required this.name,
    required this.category,
    required this.location,
    required this.address,
    required this.phone,
    required this.services,
    required this.rating,
    required this.reviewCount,
    required this.verification,
    required this.lastVerified,
    this.landmark,
    this.hours = const [],
    this.is24h = false,
    this.isEmergencyCapable = false,
    this.photos = const [],
    this.paymentMethods = const [],
    this.languages = const ['English'],
    this.licenceNumber,
    this.routable = true,
  });

  final String id;
  final String name;
  final FacilityCategory category;
  final LatLngPoint location;
  final String address;
  final String? landmark;
  final String phone;
  final List<String> services;
  final double rating;
  final int reviewCount;
  final VerificationStatus verification;
  final DateTime lastVerified;
  final List<DayHours> hours;
  final bool is24h;
  final bool isEmergencyCapable;
  final List<String> photos;
  final List<String> paymentMethods;
  final List<String> languages;
  final String? licenceNumber;

  /// False when pedestrian routing data is unavailable for this location.
  final bool routable;

  bool get isVerified => verification == VerificationStatus.verified;

  Facility withLocation(LatLngPoint p) => Facility(
        id: id,
        name: name,
        category: category,
        location: p,
        address: address,
        phone: phone,
        services: services,
        rating: rating,
        reviewCount: reviewCount,
        verification: verification,
        lastVerified: lastVerified,
        landmark: landmark,
        hours: hours,
        is24h: is24h,
        isEmergencyCapable: isEmergencyCapable,
        photos: photos,
        paymentMethods: paymentMethods,
        languages: languages,
        licenceNumber: licenceNumber,
        routable: routable,
      );

  /// PRD GEO-6: "Open now" computed from structured hours.
  OpenState openStateAt(DateTime now) {
    if (is24h) return const OpenState(true, is24h: true);
    final minute = now.hour * 60 + now.minute;

    // Yesterday's hours that run past midnight take priority in the early hours.
    final yesterday = now.weekday == 1 ? 7 : now.weekday - 1;
    for (final h in hours.where((h) => h.weekday == yesterday && h.closeMinute > 1440)) {
      if (minute < h.closeMinute - 1440) return OpenState(true, closesAtMinute: h.closeMinute);
    }
    for (final h in hours.where((h) => h.weekday == now.weekday)) {
      if (minute >= h.openMinute && minute < h.closeMinute) {
        return OpenState(true, closesAtMinute: h.closeMinute);
      }
      if (minute < h.openMinute) return OpenState(false, opensAtMinute: h.openMinute);
    }
    return const OpenState(false);
  }

  factory Facility.fromJson(Map<String, dynamic> j) => Facility(
        id: j['id'] as String,
        name: j['name'] as String,
        category: FacilityCategory.fromString(j['category'] as String),
        location: LatLngPoint.fromJson(j['location'] as Map<String, dynamic>),
        address: j['address'] as String,
        landmark: j['landmark'] as String?,
        phone: j['phone'] as String? ?? '',
        services: List<String>.from(j['services'] as List? ?? const []),
        rating: (j['rating'] as num? ?? 0).toDouble(),
        reviewCount: j['reviewCount'] as int? ?? 0,
        verification: VerificationStatus.fromString(j['verification'] as String?),
        lastVerified: DateTime.parse(j['lastVerified'] as String),
        hours: (j['hours'] as List? ?? const [])
            .map((h) => DayHours.fromJson(h as Map<String, dynamic>))
            .toList(),
        is24h: j['is24h'] as bool? ?? false,
        isEmergencyCapable: j['isEmergencyCapable'] as bool? ?? false,
        photos: List<String>.from(j['photos'] as List? ?? const []),
        paymentMethods: List<String>.from(j['paymentMethods'] as List? ?? const []),
        languages: List<String>.from(j['languages'] as List? ?? const ['English']),
        licenceNumber: j['licenceNumber'] as String?,
      );
}

/// One row of a nearby search (PRD §7.3 Nearby Facility API response).
class NearbyFacility {
  const NearbyFacility({
    required this.facility,
    required this.distanceMeters,
    required this.walkMinutes,
    required this.driveMinutes,
    required this.openState,
  });

  final Facility facility;
  final double distanceMeters;

  /// Null when the walking estimate is unavailable – the UI must say so
  /// rather than invent a value (PRD §5.1).
  final int? walkMinutes;
  final int? driveMinutes;
  final OpenState openState;

  int? minutesFor(TravelMode mode) => mode == TravelMode.walk ? walkMinutes : driveMinutes;

  factory NearbyFacility.fromJson(Map<String, dynamic> j) {
    final f = Facility.fromJson(j['facility'] as Map<String, dynamic>);
    return NearbyFacility(
      facility: f,
      distanceMeters: (j['distanceMeters'] as num).toDouble(),
      walkMinutes: j['walkEtaMinutes'] as int?,
      driveMinutes: j['driveEtaMinutes'] as int?,
      openState: f.openStateAt(DateTime.now()),
    );
  }
}

class NearbyQuery {
  const NearbyQuery({
    required this.origin,
    this.categories = const {},
    this.radiusMinutes = 5,
    this.mode = TravelMode.walk,
    this.openNow = false,
    this.only24h = false,
    this.verifiedOnly = false,
    this.text,
    this.wellness = false,
    this.limit = 30,
    this.autoExpand = true,
  });

  final LatLngPoint origin;
  final Set<FacilityCategory> categories;
  final int radiusMinutes;
  final TravelMode mode;
  final bool openNow;
  final bool only24h;
  final bool verifiedOnly;
  final String? text;
  final bool wellness;
  final int limit;
  final bool autoExpand;

  NearbyQuery copyWith({
    LatLngPoint? origin,
    Set<FacilityCategory>? categories,
    int? radiusMinutes,
    TravelMode? mode,
    bool? openNow,
    bool? only24h,
    bool? verifiedOnly,
    String? text,
    bool? wellness,
  }) =>
      NearbyQuery(
        origin: origin ?? this.origin,
        categories: categories ?? this.categories,
        radiusMinutes: radiusMinutes ?? this.radiusMinutes,
        mode: mode ?? this.mode,
        openNow: openNow ?? this.openNow,
        only24h: only24h ?? this.only24h,
        verifiedOnly: verifiedOnly ?? this.verifiedOnly,
        text: text ?? this.text,
        wellness: wellness ?? this.wellness,
        limit: limit,
        autoExpand: autoExpand,
      );

  Map<String, dynamic> toQueryParams() => {
        'lat': origin.lat,
        'lng': origin.lng,
        if (categories.isNotEmpty) 'category': categories.map((c) => c.name).join(','),
        'mode': mode.name,
        'radiusMinutes': radiusMinutes,
        'openNow': openNow,
        'is24h': only24h,
        'verified': verifiedOnly,
        if (text != null && text!.isNotEmpty) 'q': text,
        'wellness': wellness,
        'limit': limit,
        'autoExpand': autoExpand,
      };
}

class NearbyResult {
  const NearbyResult({
    required this.items,
    required this.radiusMinutes,
    required this.requestedRadiusMinutes,
    required this.latencyMs,
    required this.routingFreshness,
  });

  final List<NearbyFacility> items;
  final int radiusMinutes;
  final int requestedRadiusMinutes;
  final int latencyMs;
  final DateTime routingFreshness;

  /// GEO-S1: radius was auto-expanded because fewer than 3 results were found.
  bool get wasExpanded => radiusMinutes > requestedRadiusMinutes;
}

enum ReportIssue {
  wrongLocation('Wrong pin / location'),
  wrongHours('Wrong opening hours'),
  closed('Permanently closed'),
  wrongPhone('Wrong phone number'),
  wrongServices('Services are wrong'),
  other('Something else');

  const ReportIssue(this.label);
  final String label;
}

class FacilityReport {
  const FacilityReport({required this.facilityId, required this.issue, this.note, this.photoPath});
  final String facilityId;
  final ReportIssue issue;
  final String? note;
  final String? photoPath;

  Map<String, dynamic> toJson() => {
        'facilityId': facilityId,
        'issueType': issue.name,
        'note': note,
        'hasPhoto': photoPath != null,
      };
}
