// Facility-representative ("owner") models: onboarding, claims, listing
// management and subscriptions (PRD §5.5, §6.2, HN-005).

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/geo.dart';
import 'facility.dart';

/// PRD §5.5 Method A / claim flow review states.
enum ApplicationStatus {
  draft('Draft', AppColors.muted, Icons.edit_note_rounded),
  submitted('Submitted', AppColors.info, Icons.send_rounded),
  underReview('Under review', AppColors.amber, Icons.manage_search_rounded),
  returned('Needs correction', AppColors.coral, Icons.assignment_return_rounded),
  approved('Approved', AppColors.success, Icons.verified_rounded),
  rejected('Rejected', AppColors.emergency, Icons.cancel_rounded);

  const ApplicationStatus(this.label, this.color, this.icon);
  final String label;
  final Color color;
  final IconData icon;

  static ApplicationStatus fromString(String? v) =>
      ApplicationStatus.values.firstWhere((s) => s.name == v, orElse: () => ApplicationStatus.draft);
}

enum ApplicationKind { newListing, claim }

/// Documents a facility must upload. Requirements depend on category
/// (PRD §8: "verification requirements appropriate to their activities").
enum FacilityDocType {
  operatingLicence('Operating licence', 'State Ministry of Health / HEFAMAA licence'),
  pcnPremises('PCN premises licence', 'Pharmacy Council of Nigeria premises registration'),
  superintendentLicence('Superintendent pharmacist licence', 'Annual practising licence of the pharmacist in charge'),
  cacCertificate('CAC certificate', 'Corporate Affairs Commission registration'),
  medicalDirectorLicence('Medical director licence', 'MDCN practising licence of the medical director'),
  labAccreditation('MLSCN accreditation', 'Medical Laboratory Science Council of Nigeria'),
  ownerId('Representative ID', 'NIN slip, passport or driver’s licence'),
  proofOfOwnership('Proof of ownership', 'Utility bill, tenancy or letter on headed paper'),
  storefrontPhoto('Storefront photo', 'Clear photo of the entrance and signboard');

  const FacilityDocType(this.label, this.hint);
  final String label;
  final String hint;

  /// Required documents per category.
  static List<FacilityDocType> requiredFor(FacilityCategory c, {bool claim = false}) {
    final base = switch (c) {
      FacilityCategory.pharmacy => [pcnPremises, superintendentLicence, cacCertificate],
      FacilityCategory.lab => [labAccreditation, operatingLicence, cacCertificate],
      FacilityCategory.hospital ||
      FacilityCategory.clinic ||
      FacilityCategory.maternity ||
      FacilityCategory.emergency ||
      FacilityCategory.mentalHealth =>
        [operatingLicence, medicalDirectorLicence, cacCertificate],
      FacilityCategory.gym || FacilityCategory.spa => [cacCertificate],
      _ => [operatingLicence, cacCertificate],
    };
    return [...base, ownerId, if (claim) proofOfOwnership, storefrontPhoto];
  }
}

class UploadedDocument {
  const UploadedDocument({required this.type, required this.fileName, required this.uploadedAt});
  final FacilityDocType type;
  final String fileName;
  final DateTime uploadedAt;

  Map<String, dynamic> toJson() => {'type': type.name, 'fileName': fileName, 'uploadedAt': uploadedAt.toIso8601String()};

  factory UploadedDocument.fromJson(Map<String, dynamic> j) => UploadedDocument(
        type: FacilityDocType.values.byName(j['type'] as String),
        fileName: j['fileName'] as String,
        uploadedAt: DateTime.parse(j['uploadedAt'] as String),
      );
}

/// Everything a representative submits. Also used for change requests.
class FacilityApplication {
  const FacilityApplication({
    required this.id,
    required this.kind,
    required this.status,
    required this.name,
    required this.category,
    required this.address,
    required this.location,
    required this.phone,
    this.email,
    this.landmark,
    this.licenceNumber,
    this.services = const [],
    this.hours = const [],
    this.is24h = false,
    this.isEmergencyCapable = false,
    this.paymentMethods = const [],
    this.documents = const [],
    this.claimedFacilityId,
    this.submittedAt,
    this.reviewerNote,
    this.history = const [],
  });

  final String id;
  final ApplicationKind kind;
  final ApplicationStatus status;
  final String name;
  final FacilityCategory category;
  final String address;
  final LatLngPoint location;
  final String phone;
  final String? email;
  final String? landmark;
  final String? licenceNumber;
  final List<String> services;
  final List<DayHours> hours;
  final bool is24h;
  final bool isEmergencyCapable;
  final List<String> paymentMethods;
  final List<UploadedDocument> documents;
  final String? claimedFacilityId;
  final DateTime? submittedAt;

  /// Set by the verification officer when returning or rejecting.
  final String? reviewerNote;
  final List<ApplicationEvent> history;

  /// Admin SLA for facility verification (PRD 2.3: within 72 hours).
  DateTime? get reviewDueBy => submittedAt?.add(const Duration(hours: 72));

  List<FacilityDocType> get missingDocuments {
    final have = documents.map((d) => d.type).toSet();
    return FacilityDocType.requiredFor(category, claim: kind == ApplicationKind.claim).where((t) => !have.contains(t)).toList();
  }

  FacilityApplication copyWith({
    ApplicationStatus? status,
    String? name,
    FacilityCategory? category,
    String? address,
    LatLngPoint? location,
    String? phone,
    String? email,
    String? landmark,
    String? licenceNumber,
    List<String>? services,
    List<DayHours>? hours,
    bool? is24h,
    bool? isEmergencyCapable,
    List<String>? paymentMethods,
    List<UploadedDocument>? documents,
    DateTime? submittedAt,
    String? reviewerNote,
    List<ApplicationEvent>? history,
  }) =>
      FacilityApplication(
        id: id,
        kind: kind,
        status: status ?? this.status,
        name: name ?? this.name,
        category: category ?? this.category,
        address: address ?? this.address,
        location: location ?? this.location,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        landmark: landmark ?? this.landmark,
        licenceNumber: licenceNumber ?? this.licenceNumber,
        services: services ?? this.services,
        hours: hours ?? this.hours,
        is24h: is24h ?? this.is24h,
        isEmergencyCapable: isEmergencyCapable ?? this.isEmergencyCapable,
        paymentMethods: paymentMethods ?? this.paymentMethods,
        documents: documents ?? this.documents,
        claimedFacilityId: claimedFacilityId,
        submittedAt: submittedAt ?? this.submittedAt,
        reviewerNote: reviewerNote ?? this.reviewerNote,
        history: history ?? this.history,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'name': name,
        'category': category.name,
        'address': address,
        'landmark': landmark,
        'location': location.toJson(),
        'phone': phone,
        'email': email,
        'licenceNumber': licenceNumber,
        'services': services,
        'hours': hours.map((h) => h.toJson()).toList(),
        'is24h': is24h,
        'isEmergencyCapable': isEmergencyCapable,
        'paymentMethods': paymentMethods,
        'documents': documents.map((d) => d.toJson()).toList(),
        'claimedFacilityId': claimedFacilityId,
      };

  factory FacilityApplication.fromJson(Map<String, dynamic> j) => FacilityApplication(
        id: j['id'] as String,
        kind: ApplicationKind.values.byName(j['kind'] as String),
        status: ApplicationStatus.fromString(j['status'] as String?),
        name: j['name'] as String,
        category: FacilityCategory.fromString(j['category'] as String),
        address: j['address'] as String,
        landmark: j['landmark'] as String?,
        location: LatLngPoint.fromJson(j['location'] as Map<String, dynamic>),
        phone: j['phone'] as String,
        email: j['email'] as String?,
        licenceNumber: j['licenceNumber'] as String?,
        services: List<String>.from(j['services'] as List? ?? const []),
        hours: (j['hours'] as List? ?? const []).map((h) => DayHours.fromJson(h as Map<String, dynamic>)).toList(),
        is24h: j['is24h'] as bool? ?? false,
        isEmergencyCapable: j['isEmergencyCapable'] as bool? ?? false,
        paymentMethods: List<String>.from(j['paymentMethods'] as List? ?? const []),
        documents: (j['documents'] as List? ?? const []).map((d) => UploadedDocument.fromJson(d as Map<String, dynamic>)).toList(),
        claimedFacilityId: j['claimedFacilityId'] as String?,
        submittedAt: j['submittedAt'] == null ? null : DateTime.parse(j['submittedAt'] as String),
        reviewerNote: j['reviewerNote'] as String?,
        history: (j['history'] as List? ?? const []).map((e) => ApplicationEvent.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class ApplicationEvent {
  const ApplicationEvent(this.status, this.at, [this.note]);
  final ApplicationStatus status;
  final DateTime at;
  final String? note;

  factory ApplicationEvent.fromJson(Map<String, dynamic> j) => ApplicationEvent(
        ApplicationStatus.fromString(j['status'] as String?),
        DateTime.parse(j['at'] as String),
        j['note'] as String?,
      );
}

/// A possible duplicate found before submitting (PRD §5.5).
class DuplicateCandidate {
  const DuplicateCandidate({required this.facility, required this.distanceMeters, required this.reason});
  final Facility facility;
  final double distanceMeters;
  final String reason;
}

/// Listing performance (Growth/Premium analytics).
class ListingStats {
  const ListingStats({
    required this.views,
    required this.calls,
    required this.directions,
    required this.saves,
    required this.dailyViews,
    required this.prescriptionHandoffs,
    required this.searchAppearances,
  });

  final int views;
  final int calls;
  final int directions;
  final int saves;
  final List<int> dailyViews;
  final int prescriptionHandoffs;
  final int searchAppearances;
}

/// An edit to a live listing waiting for admin approval (GEO-10).
class ChangeRequest {
  const ChangeRequest({required this.id, required this.summary, required this.submittedAt, required this.status});
  final String id;
  final String summary;
  final DateTime submittedAt;
  final ApplicationStatus status;
}

class FacilityReview {
  const FacilityReview({required this.author, required this.stars, required this.text, required this.date, this.reply});
  final String author;
  final int stars;
  final String text;
  final DateTime date;
  final String? reply;
}

/// PRD §6.2 facility plans. Payment never grants verification or ranking.
class FacilityPlan {
  const FacilityPlan({required this.id, required this.name, required this.pricePerMonth, required this.features, this.highlight = false});
  final String id;
  final String name;
  final int pricePerMonth;
  final List<String> features;
  final bool highlight;
}

class FacilitySubscription {
  const FacilitySubscription({required this.planId, required this.renewsAt, required this.active});
  final String planId;
  final DateTime renewsAt;
  final bool active;
}

/// What the facility home screen needs in one call.
class FacilityWorkspace {
  const FacilityWorkspace({
    required this.application,
    this.facility,
    this.stats,
    this.subscription,
    this.changeRequests = const [],
    this.openReports = 0,
  });

  final FacilityApplication? application;

  /// Present once approved and published.
  final Facility? facility;
  final ListingStats? stats;
  final FacilitySubscription? subscription;
  final List<ChangeRequest> changeRequests;
  final int openReports;

  bool get isLive => facility != null && application?.status == ApplicationStatus.approved;
}
