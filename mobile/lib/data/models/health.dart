import 'package:flutter/material.dart';

class Allergy {
  const Allergy({required this.substance, required this.reaction, required this.severity, this.drugGroup});
  final String substance;
  final String reaction;
  final String severity;

  /// Drug class used for prescribing checks (e.g. "penicillin").
  final String? drugGroup;

  factory Allergy.fromJson(Map<String, dynamic> j) => Allergy(
        substance: j['substance'] as String,
        reaction: j['reaction'] as String? ?? '',
        severity: j['severity'] as String? ?? 'moderate',
        drugGroup: j['drugGroup'] as String?,
      );
}

class Vital {
  const Vital({required this.label, required this.value, required this.unit, required this.recordedAt, required this.icon});
  final String label;
  final String value;
  final String unit;
  final DateTime recordedAt;
  final IconData icon;
}

class MedicalDocument {
  const MedicalDocument({required this.id, required this.title, required this.type, required this.date, this.source});
  final String id;
  final String title;
  final String type;
  final DateTime date;
  final String? source;

  factory MedicalDocument.fromJson(Map<String, dynamic> j) => MedicalDocument(
        id: j['id'] as String,
        title: j['title'] as String,
        type: j['type'] as String,
        date: DateTime.parse(j['date'] as String),
        source: j['source'] as String?,
      );
}

class HealthProfile {
  const HealthProfile({
    required this.bloodGroup,
    required this.genotype,
    required this.allergies,
    required this.conditions,
    required this.medications,
    required this.vitals,
    required this.documents,
  });

  final String bloodGroup;
  final String genotype;
  final List<Allergy> allergies;
  final List<String> conditions;
  final List<String> medications;
  final List<Vital> vitals;
  final List<MedicalDocument> documents;
}

class FamilyMember {
  const FamilyMember({required this.id, required this.name, required this.relation, required this.age, this.avatarUrl});
  final String id;
  final String name;
  final String relation;
  final int age;
  final String? avatarUrl;

  factory FamilyMember.fromJson(Map<String, dynamic> j) => FamilyMember(
        id: j['id'] as String,
        name: j['name'] as String,
        relation: j['relation'] as String,
        age: j['age'] as int,
        avatarUrl: j['avatarUrl'] as String?,
      );
}

class EmergencyContact {
  const EmergencyContact({required this.name, required this.phone, required this.relation});
  final String name;
  final String phone;
  final String relation;

  factory EmergencyContact.fromJson(Map<String, dynamic> j) => EmergencyContact(
        name: j['name'] as String,
        phone: j['phone'] as String,
        relation: j['relation'] as String? ?? '',
      );
}

enum NotificationKind { appointment, prescription, payment, system, safety }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.kind,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final NotificationKind kind;
  final bool isRead;

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id'] as String,
        title: j['title'] as String,
        body: j['body'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        kind: NotificationKind.values.byName(j['kind'] as String? ?? 'system'),
        isRead: j['isRead'] as bool? ?? false,
      );
}

class HealthTip {
  const HealthTip({required this.title, required this.body, required this.imageUrl, required this.tag});
  final String title;
  final String body;
  final String imageUrl;
  final String tag;
}
