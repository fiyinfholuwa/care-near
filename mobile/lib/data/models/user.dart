/// Patients, doctors and facility representatives (PRD §9 roles) share one app.
enum UserRole { patient, doctor, facility }

UserRole userRoleFromString(String? v) =>
    UserRole.values.firstWhere((r) => r.name == v, orElse: () => UserRole.patient);

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.email,
    this.avatarUrl,
    this.dateOfBirth,
    this.sex,
  });

  final String id;
  final String name;
  final String phone;
  final UserRole role;
  final String? email;
  final String? avatarUrl;
  final DateTime? dateOfBirth;
  final String? sex;

  String get firstName => name.replaceAll('Dr. ', '').split(' ').first;

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as String,
        name: j['name'] as String,
        phone: j['phone'] as String? ?? '',
        role: userRoleFromString(j['role'] as String?),
        email: j['email'] as String?,
        avatarUrl: j['avatarUrl'] as String?,
        dateOfBirth: j['dateOfBirth'] == null ? null : DateTime.parse(j['dateOfBirth'] as String),
        sex: j['sex'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'role': role.name,
        'email': email,
        'avatarUrl': avatarUrl,
        'dateOfBirth': dateOfBirth?.toIso8601String(),
        'sex': sex,
      };
}

class AuthSession {
  const AuthSession({required this.token, required this.user, this.isNewUser = false});
  final String token;
  final AppUser user;
  final bool isNewUser;

  factory AuthSession.fromJson(Map<String, dynamic> j) => AuthSession(
        token: j['token'] as String,
        user: AppUser.fromJson(j['user'] as Map<String, dynamic>),
        isNewUser: j['isNewUser'] as bool? ?? false,
      );
}

class RegistrationData {
  const RegistrationData({
    required this.name,
    required this.dateOfBirth,
    required this.sex,
    required this.role,
    this.email,
    this.acceptedTerms = false,
    this.acceptedPrivacy = false,
    this.acceptedTelemedicine = false,
    this.specialty,
    this.licenceNumber,
  });

  final String name;
  final DateTime dateOfBirth;
  final String sex;
  final UserRole role;
  final String? email;
  final bool acceptedTerms;
  final bool acceptedPrivacy;
  final bool acceptedTelemedicine;
  final String? specialty;
  final String? licenceNumber;

  Map<String, dynamic> toJson() => {
        'name': name,
        'dateOfBirth': dateOfBirth.toIso8601String(),
        'sex': sex,
        'role': role.name,
        'email': email,
        'consents': {
          'terms': acceptedTerms,
          'privacy': acceptedPrivacy,
          'telemedicine': acceptedTelemedicine,
        },
        'specialty': specialty,
        'licenceNumber': licenceNumber,
      };
}
