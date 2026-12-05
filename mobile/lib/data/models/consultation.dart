import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'doctor.dart';

/// PRD §5.3 appointment lifecycle.
enum AppointmentStatus {
  requested('Requested', AppColors.muted),
  booked('Booked', AppColors.info),
  confirmed('Confirmed', AppColors.primary),
  ready('Ready', AppColors.accent),
  inProgress('In progress', AppColors.amber),
  completed('Completed', AppColors.success),
  cancelled('Cancelled', AppColors.muted),
  rescheduled('Rescheduled', AppColors.info),
  noShow('No-show', AppColors.coral),
  failed('Failed', AppColors.emergency),
  refunded('Refunded', AppColors.inkSoft),
  disputed('Disputed', AppColors.coral);

  const AppointmentStatus(this.label, this.color);
  final String label;
  final Color color;

  bool get isUpcoming => this == booked || this == confirmed || this == ready || this == rescheduled;

  static AppointmentStatus fromString(String? v) =>
      AppointmentStatus.values.firstWhere((s) => s.name == v, orElse: () => AppointmentStatus.requested);
}

class Appointment {
  const Appointment({
    required this.id,
    required this.doctor,
    required this.start,
    required this.channel,
    required this.status,
    required this.fee,
    this.reason,
    this.patientName,
  });

  final String id;
  final Doctor doctor;
  final DateTime start;
  final ConsultChannel channel;
  final AppointmentStatus status;
  final int fee;
  final String? reason;
  final String? patientName;

  Appointment copyWith({AppointmentStatus? status, DateTime? start}) => Appointment(
        id: id,
        doctor: doctor,
        start: start ?? this.start,
        channel: channel,
        status: status ?? this.status,
        fee: fee,
        reason: reason,
        patientName: patientName,
      );

  factory Appointment.fromJson(Map<String, dynamic> j) => Appointment(
        id: j['id'] as String,
        doctor: Doctor.fromJson(j['doctor'] as Map<String, dynamic>),
        start: DateTime.parse(j['start'] as String),
        channel: ConsultChannel.fromString(j['channel'] as String?),
        status: AppointmentStatus.fromString(j['status'] as String?),
        fee: j['fee'] as int,
        reason: j['reason'] as String?,
        patientName: j['patientName'] as String?,
      );
}

// ---------------------------------------------------------------- Triage

class Symptom {
  const Symptom(this.id, this.label, this.icon, {this.isRedFlag = false});
  final String id;
  final String label;
  final IconData icon;

  /// PRD §7.2: chest pain, difficulty breathing, heavy bleeding, stroke signs,
  /// suicidal thoughts interrupt the flow with emergency guidance.
  final bool isRedFlag;
}

class TriageRequest {
  const TriageRequest({
    required this.symptomIds,
    required this.description,
    required this.durationLabel,
    required this.severity,
    this.forMemberId,
  });

  final List<String> symptomIds;
  final String description;
  final String durationLabel;
  final int severity;
  final String? forMemberId;

  Map<String, dynamic> toJson() => {
        'symptoms': symptomIds,
        'description': description,
        'duration': durationLabel,
        'severity': severity,
        'forMemberId': forMemberId,
      };
}

class TriageResult {
  const TriageResult({required this.isRedFlag, this.ruleId, this.guidance = const [], this.suggestedSpecialty});
  final bool isRedFlag;
  final String? ruleId;
  final List<String> guidance;
  final String? suggestedSpecialty;

  factory TriageResult.fromJson(Map<String, dynamic> j) => TriageResult(
        isRedFlag: j['isRedFlag'] as bool,
        ruleId: j['ruleId'] as String?,
        guidance: List<String>.from(j['guidance'] as List? ?? const []),
        suggestedSpecialty: j['suggestedSpecialty'] as String?,
      );
}

// ---------------------------------------------------------------- Queue

enum QueuePhase { waiting, matched, connected, timedOut }

/// TM-6 waiting room state.
class QueueStatus {
  const QueueStatus({
    required this.ticketId,
    required this.phase,
    required this.position,
    required this.estimatedWaitSeconds,
    this.doctor,
    this.consultationId,
  });

  final String ticketId;
  final QueuePhase phase;
  final int position;
  final int estimatedWaitSeconds;
  final Doctor? doctor;
  final String? consultationId;

  factory QueueStatus.fromJson(Map<String, dynamic> j) => QueueStatus(
        ticketId: j['ticketId'] as String,
        phase: QueuePhase.values.byName(j['phase'] as String),
        position: j['position'] as int,
        estimatedWaitSeconds: j['estimatedWaitSeconds'] as int,
        doctor: j['doctor'] == null ? null : Doctor.fromJson(j['doctor'] as Map<String, dynamic>),
        consultationId: j['consultationId'] as String?,
      );
}

// ---------------------------------------------------------------- Consultation

enum ConsultationStatus { waiting, active, interrupted, completed, cancelled }

class Consultation {
  const Consultation({
    required this.id,
    required this.doctor,
    required this.channel,
    required this.status,
    required this.startedAt,
    required this.reason,
    this.endedAt,
    this.summary,
    this.prescriptionId,
    this.rating,
    this.followUpUntil,
    this.patientName,
  });

  final String id;
  final Doctor doctor;
  final ConsultChannel channel;
  final ConsultationStatus status;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String reason;
  final String? summary;
  final String? prescriptionId;
  final int? rating;
  final DateTime? followUpUntil;
  final String? patientName;

  bool get followUpOpen => followUpUntil != null && DateTime.now().isBefore(followUpUntil!);

  Consultation copyWith({
    ConsultationStatus? status,
    DateTime? endedAt,
    String? summary,
    String? prescriptionId,
    int? rating,
    DateTime? followUpUntil,
    ConsultChannel? channel,
  }) =>
      Consultation(
        id: id,
        doctor: doctor,
        channel: channel ?? this.channel,
        status: status ?? this.status,
        startedAt: startedAt,
        endedAt: endedAt ?? this.endedAt,
        reason: reason,
        summary: summary ?? this.summary,
        prescriptionId: prescriptionId ?? this.prescriptionId,
        rating: rating ?? this.rating,
        followUpUntil: followUpUntil ?? this.followUpUntil,
        patientName: patientName,
      );

  factory Consultation.fromJson(Map<String, dynamic> j) => Consultation(
        id: j['id'] as String,
        doctor: Doctor.fromJson(j['doctor'] as Map<String, dynamic>),
        channel: ConsultChannel.fromString(j['channel'] as String?),
        status: ConsultationStatus.values.byName(j['status'] as String),
        startedAt: DateTime.parse(j['startedAt'] as String),
        endedAt: j['endedAt'] == null ? null : DateTime.parse(j['endedAt'] as String),
        reason: j['reason'] as String? ?? '',
        summary: j['summary'] as String?,
        prescriptionId: j['prescriptionId'] as String?,
        rating: j['rating'] as int?,
        followUpUntil: j['followUpUntil'] == null ? null : DateTime.parse(j['followUpUntil'] as String),
        patientName: j['patientName'] as String?,
      );
}

enum MessageKind { text, image, file, system }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.sentAt,
    this.kind = MessageKind.text,
    this.isRead = false,
  });

  final String id;
  final String senderId;
  final String text;
  final DateTime sentAt;
  final MessageKind kind;
  final bool isRead;

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: j['id'] as String,
        senderId: j['senderId'] as String,
        text: j['text'] as String,
        sentAt: DateTime.parse(j['sentAt'] as String),
        kind: MessageKind.values.byName(j['kind'] as String? ?? 'text'),
        isRead: j['isRead'] as bool? ?? false,
      );
}

// ---------------------------------------------------------------- Prescription

class PrescriptionItem {
  const PrescriptionItem({
    required this.drug,
    required this.dose,
    required this.frequency,
    required this.durationDays,
    this.instructions,
  });

  final String drug;
  final String dose;
  final String frequency;
  final int durationDays;
  final String? instructions;

  factory PrescriptionItem.fromJson(Map<String, dynamic> j) => PrescriptionItem(
        drug: j['drug'] as String,
        dose: j['dose'] as String,
        frequency: j['frequency'] as String,
        durationDays: j['durationDays'] as int,
        instructions: j['instructions'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'drug': drug,
        'dose': dose,
        'frequency': frequency,
        'durationDays': durationDays,
        'instructions': instructions,
      };
}

class Prescription {
  const Prescription({
    required this.id,
    required this.code,
    required this.doctorName,
    required this.doctorLicence,
    required this.patientName,
    required this.issuedAt,
    required this.items,
    required this.signature,
    this.consultationId,
    this.diagnosis,
  });

  final String id;

  /// Short human-readable code also encoded in the QR (PT-S3).
  final String code;
  final String doctorName;
  final String doctorLicence;
  final String patientName;
  final DateTime issuedAt;
  final List<PrescriptionItem> items;
  final String signature;
  final String? consultationId;
  final String? diagnosis;

  bool get isActive =>
      items.any((i) => issuedAt.add(Duration(days: i.durationDays)).isAfter(DateTime.now()));

  /// Payload a pharmacist scans to verify prescription and doctor licence.
  String get qrPayload => 'carenear://rx/verify?code=$code&lic=$doctorLicence&sig=$signature';

  factory Prescription.fromJson(Map<String, dynamic> j) => Prescription(
        id: j['id'] as String,
        code: j['code'] as String,
        doctorName: j['doctorName'] as String,
        doctorLicence: j['doctorLicence'] as String,
        patientName: j['patientName'] as String,
        issuedAt: DateTime.parse(j['issuedAt'] as String),
        items: (j['items'] as List).map((i) => PrescriptionItem.fromJson(i as Map<String, dynamic>)).toList(),
        signature: j['signature'] as String,
        consultationId: j['consultationId'] as String?,
        diagnosis: j['diagnosis'] as String?,
      );
}
