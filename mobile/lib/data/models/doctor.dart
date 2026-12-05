import 'package:flutter/material.dart';

enum ConsultChannel {
  chat('Chat', Icons.chat_bubble_rounded),
  audio('Audio call', Icons.call_rounded),
  video('Video call', Icons.videocam_rounded);

  const ConsultChannel(this.label, this.icon);
  final String label;
  final IconData icon;

  static ConsultChannel fromString(String? v) =>
      ConsultChannel.values.firstWhere((c) => c.name == v, orElse: () => ConsultChannel.chat);
}

class Doctor {
  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.photoUrl,
    required this.qualifications,
    required this.yearsExperience,
    required this.languages,
    required this.rating,
    required this.reviewCount,
    required this.fee,
    required this.isOnline,
    required this.isVerified,
    required this.licenceNumber,
    required this.bio,
    required this.gender,
    this.channels = ConsultChannel.values,
    this.nextAvailable,
    this.consultCount = 0,
  });

  final String id;
  final String name;
  final String specialty;
  final String photoUrl;
  final List<String> qualifications;
  final int yearsExperience;
  final List<String> languages;
  final double rating;
  final int reviewCount;
  final int fee;
  final bool isOnline;
  final bool isVerified;
  final String licenceNumber;
  final String bio;
  final String gender;
  final List<ConsultChannel> channels;
  final DateTime? nextAvailable;
  final int consultCount;

  factory Doctor.fromJson(Map<String, dynamic> j) => Doctor(
        id: j['id'] as String,
        name: j['name'] as String,
        specialty: j['specialty'] as String,
        photoUrl: j['photoUrl'] as String? ?? '',
        qualifications: List<String>.from(j['qualifications'] as List? ?? const []),
        yearsExperience: j['yearsExperience'] as int? ?? 0,
        languages: List<String>.from(j['languages'] as List? ?? const ['English']),
        rating: (j['rating'] as num? ?? 0).toDouble(),
        reviewCount: j['reviewCount'] as int? ?? 0,
        fee: j['fee'] as int,
        isOnline: j['isOnline'] as bool? ?? false,
        isVerified: j['isVerified'] as bool? ?? false,
        licenceNumber: j['licenceNumber'] as String? ?? '',
        bio: j['bio'] as String? ?? '',
        gender: j['gender'] as String? ?? '',
        channels: (j['channels'] as List? ?? ConsultChannel.values.map((c) => c.name).toList())
            .map((c) => ConsultChannel.fromString(c as String))
            .toList(),
        nextAvailable: j['nextAvailable'] == null ? null : DateTime.parse(j['nextAvailable'] as String),
        consultCount: j['consultCount'] as int? ?? 0,
      );
}

class DoctorFilter {
  const DoctorFilter({
    this.specialty,
    this.query,
    this.gender,
    this.language,
    this.onlineOnly = false,
    this.maxFee,
    this.sort = DoctorSort.recommended,
  });

  final String? specialty;
  final String? query;
  final String? gender;
  final String? language;
  final bool onlineOnly;
  final int? maxFee;
  final DoctorSort sort;

  Map<String, dynamic> toQueryParams() => {
        'specialty': specialty,
        'q': query,
        'gender': gender,
        'language': language,
        'online': onlineOnly ? true : null,
        'maxFee': maxFee,
        'sort': sort.name,
      };
}

enum DoctorSort { recommended, rating, priceLow, experience }

class Review {
  const Review({required this.author, required this.stars, required this.text, required this.date});
  final String author;
  final int stars;
  final String text;
  final DateTime date;

  factory Review.fromJson(Map<String, dynamic> j) => Review(
        author: j['author'] as String,
        stars: j['stars'] as int,
        text: j['text'] as String? ?? '',
        date: DateTime.parse(j['date'] as String),
      );
}

class TimeSlot {
  const TimeSlot({required this.id, required this.start, required this.isAvailable});
  final String id;
  final DateTime start;
  final bool isAvailable;

  factory TimeSlot.fromJson(Map<String, dynamic> j) => TimeSlot(
        id: j['id'] as String,
        start: DateTime.parse(j['start'] as String),
        isAvailable: j['isAvailable'] as bool,
      );
}
