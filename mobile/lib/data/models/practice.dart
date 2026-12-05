// Doctor-side ("practice") models.

import 'doctor.dart';
import 'health.dart';

/// DR-S1: an incoming instant request with triage summary.
class ConsultRequest {
  const ConsultRequest({
    required this.id,
    required this.patientName,
    required this.patientAge,
    required this.patientSex,
    required this.symptoms,
    required this.triageSummary,
    required this.channel,
    required this.fee,
    required this.receivedAt,
    this.isRedFlag = false,
    this.patientPhotoUrl,
  });

  final String id;
  final String patientName;
  final int patientAge;
  final String patientSex;
  final List<String> symptoms;
  final String triageSummary;
  final ConsultChannel channel;
  final int fee;
  final DateTime receivedAt;
  final bool isRedFlag;
  final String? patientPhotoUrl;

  factory ConsultRequest.fromJson(Map<String, dynamic> j) => ConsultRequest(
        id: j['id'] as String,
        patientName: j['patientName'] as String,
        patientAge: j['patientAge'] as int,
        patientSex: j['patientSex'] as String,
        symptoms: List<String>.from(j['symptoms'] as List),
        triageSummary: j['triageSummary'] as String,
        channel: ConsultChannel.fromString(j['channel'] as String?),
        fee: j['fee'] as int,
        receivedAt: DateTime.parse(j['receivedAt'] as String),
        isRedFlag: j['isRedFlag'] as bool? ?? false,
        patientPhotoUrl: j['patientPhotoUrl'] as String?,
      );
}

/// DR-S1: patient context visible once the room opens.
class PatientChart {
  const PatientChart({
    required this.patientId,
    required this.name,
    required this.age,
    required this.sex,
    required this.allergies,
    required this.conditions,
    required this.currentMedications,
    required this.pastConsults,
    required this.bloodGroup,
    this.photoUrl,
  });

  final String patientId;
  final String name;
  final int age;
  final String sex;
  final List<Allergy> allergies;
  final List<String> conditions;
  final List<String> currentMedications;
  final List<String> pastConsults;
  final String bloodGroup;
  final String? photoUrl;
}

class Drug {
  const Drug({
    required this.id,
    required this.name,
    required this.strength,
    required this.drugClass,
    this.allergyGroup,
    this.interactsWith = const [],
    this.defaultDose,
    this.defaultFrequency,
  });

  final String id;
  final String name;
  final String strength;
  final String drugClass;

  /// Matches [Allergy.drugGroup] for blocking allergy warnings (DR-S2).
  final String? allergyGroup;

  /// Lower-case medication names this drug interacts with.
  final List<String> interactsWith;
  final String? defaultDose;
  final String? defaultFrequency;

  factory Drug.fromJson(Map<String, dynamic> j) => Drug(
        id: j['id'] as String,
        name: j['name'] as String,
        strength: j['strength'] as String,
        drugClass: j['drugClass'] as String,
        allergyGroup: j['allergyGroup'] as String?,
        interactsWith: List<String>.from(j['interactsWith'] as List? ?? const []),
        defaultDose: j['defaultDose'] as String?,
        defaultFrequency: j['defaultFrequency'] as String?,
      );
}

enum SafetyWarningKind { allergy, interaction }

class SafetyWarning {
  const SafetyWarning({required this.kind, required this.message, required this.blocking});
  final SafetyWarningKind kind;
  final String message;
  final bool blocking;
}

class SoapNote {
  const SoapNote({this.subjective = '', this.objective = '', this.assessment = '', this.plan = ''});
  final String subjective;
  final String objective;
  final String assessment;
  final String plan;

  Map<String, dynamic> toJson() =>
      {'subjective': subjective, 'objective': objective, 'assessment': assessment, 'plan': plan};
}

/// DR-S3: per-consult earnings.
class EarningEntry {
  const EarningEntry({
    required this.consultationId,
    required this.patientName,
    required this.date,
    required this.fee,
    required this.commissionRate,
    required this.channel,
  });

  final String consultationId;
  final String patientName;
  final DateTime date;
  final int fee;
  final double commissionRate;
  final ConsultChannel channel;

  int get commission => (fee * commissionRate).round();
  int get net => fee - commission;

  factory EarningEntry.fromJson(Map<String, dynamic> j) => EarningEntry(
        consultationId: j['consultationId'] as String,
        patientName: j['patientName'] as String,
        date: DateTime.parse(j['date'] as String),
        fee: j['fee'] as int,
        commissionRate: (j['commissionRate'] as num).toDouble(),
        channel: ConsultChannel.fromString(j['channel'] as String?),
      );
}

enum PayoutStatus { requested, processing, paid, failed }

class Payout {
  const Payout({required this.id, required this.amount, required this.requestedAt, required this.status, this.bank});
  final String id;
  final int amount;
  final DateTime requestedAt;
  final PayoutStatus status;
  final String? bank;

  /// DR-S3: funds arrive within 72 hours.
  DateTime get expectedBy => requestedAt.add(const Duration(hours: 72));

  factory Payout.fromJson(Map<String, dynamic> j) => Payout(
        id: j['id'] as String,
        amount: j['amount'] as int,
        requestedAt: DateTime.parse(j['requestedAt'] as String),
        status: PayoutStatus.values.byName(j['status'] as String),
        bank: j['bank'] as String?,
      );
}

class EarningsSummary {
  const EarningsSummary({
    required this.availableBalance,
    required this.todayNet,
    required this.weekNet,
    required this.monthNet,
    required this.entries,
    required this.payouts,
    required this.weeklySeries,
    required this.minPayout,
  });

  final int availableBalance;
  final int todayNet;
  final int weekNet;
  final int monthNet;
  final List<EarningEntry> entries;
  final List<Payout> payouts;

  /// Net earnings for the last 7 days, oldest first.
  final List<int> weeklySeries;
  final int minPayout;
}

enum DoctorVerificationStep { applied, documentsReviewed, licenceVerified, trainingCompleted, live }

class DoctorPracticeProfile {
  const DoctorPracticeProfile({
    required this.doctor,
    required this.verificationStep,
    required this.isOnline,
    required this.todayConsults,
    required this.acceptanceRate,
    required this.slotMinutes,
  });

  final Doctor doctor;
  final DoctorVerificationStep verificationStep;
  final bool isOnline;
  final int todayConsults;
  final double acceptanceRate;
  final int slotMinutes;

  bool get canGoOnline => verificationStep == DoctorVerificationStep.live;
}

class AvailabilityBlock {
  const AvailabilityBlock({required this.weekday, required this.startMinute, required this.endMinute});
  final int weekday;
  final int startMinute;
  final int endMinute;

  Map<String, dynamic> toJson() => {'weekday': weekday, 'start': startMinute, 'end': endMinute};
}

class PatientSummary {
  const PatientSummary({
    required this.id,
    required this.name,
    required this.age,
    required this.sex,
    required this.lastConsult,
    required this.lastReason,
    this.photoUrl,
    this.followUpDue,
  });

  final String id;
  final String name;
  final int age;
  final String sex;
  final DateTime lastConsult;
  final String lastReason;
  final String? photoUrl;
  final DateTime? followUpDue;
}
