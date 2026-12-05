// Demo data for the CareNear build. Everything here mirrors the JSON the
// backend will return; swapping to the API needs no UI changes.

import 'package:flutter/material.dart';

import '../../core/utils/geo.dart';
import '../models/models.dart';

class Img {
  Img._();
  static String _u(String id, [int w = 800]) => 'https://images.unsplash.com/$id?w=$w&q=70&auto=format&fit=crop';

  // Facilities / scenes
  static final pharmacy = _u('photo-1586015555751-63bb77f4322a');
  static final pharmacyShelf = _u('photo-1631549916768-4119b2e5f926');
  static final hospital = _u('photo-1519494026892-80bbd2d6fd0d');
  static final hospitalHall = _u('photo-1538108149393-fbbd81895907');
  static final clinic = _u('photo-1631217868264-e5b90bb7e133');
  static final lab = _u('photo-1579684385127-1ef15d508118');
  static final labTubes = _u('photo-1582719471384-894fbb16e074');
  static final dentist = _u('photo-1629909613654-28e377c37b09');
  static final eye = _u('photo-1551076805-e1869033e561');
  static final gym = _u('photo-1534438327276-14e5300c3a48');
  static final telehealth = _u('photo-1576091160550-2173dba999ef');
  static final stethoscope = _u('photo-1505751172876-fa1923c5c528');
  static final pills = _u('photo-1584982751601-97dcc096659c');
  static final care = _u('photo-1532938911079-1b06ac7ceec7');
  static final heart = _u('photo-1559757148-5c350d0d3c56');
  static final consult = _u('photo-1587351021759-3e566b6af7cc');
  static final ward = _u('photo-1516549655169-df83a0774514');

  // People
  static final drBello = _u('photo-1612349317150-e413f6a5b16d', 400);
  static final drAdaeze = _u('photo-1559839734-2b71ea197ec2', 400);
  static final drOkafor = _u('photo-1622253692010-333f2da6031d', 400);
  static final drFatima = _u('photo-1594824476967-48c8b964273f', 400);
  static final drKunle = _u('photo-1537368910025-700350fe46c7', 400);
  static final drNkechi = _u('photo-1651008376811-b90baee60c1f', 400);
  static final drEmeka = _u('photo-1582750433449-648ed127bb54', 400);
  static final drTemi = _u('photo-1638202993928-7267aad84c31', 400);
  static final amaka = _u('photo-1531123897727-8f129e1688ce', 400);
  static final tunde = _u('photo-1507003211169-0a1dd7228f2d', 400);
  static final ngozi = _u('photo-1573497019940-1c28c88b4f3e', 400);
  static final chinedu = _u('photo-1506277886164-e25aa3f4ef7f', 400);
  static final bisi = _u('photo-1494790108377-be9c29b29330', 400);
  static final kemi = _u('photo-1580489944761-15a19d654956', 400);
}

class MockData {
  MockData._();

  /// Demo origin: Yaba, Lagos.
  static const origin = LatLngPoint(6.5095, 3.3711);

  static const otpCode = '123456';

  static final patientUser = AppUser(
    id: 'usr_amaka',
    name: 'Amaka Obi',
    phone: '+2348031234567',
    email: 'amaka@example.com',
    role: UserRole.patient,
    avatarUrl: Img.amaka,
    dateOfBirth: DateTime(1997, 4, 12),
    sex: 'Female',
  );

  static final doctorUser = AppUser(
    id: 'usr_bello',
    name: 'Dr. Ibrahim Bello',
    phone: '+2348057654321',
    email: 'bello@example.com',
    role: UserRole.doctor,
    avatarUrl: Img.drBello,
    sex: 'Male',
  );

  static final facilityUser = AppUser(
    id: 'usr_chinedu',
    name: 'Chinedu Okeke',
    phone: '+2348061230000',
    email: 'chinedu@greenleafpharmacy.ng',
    role: UserRole.facility,
    avatarUrl: Img.chinedu,
    sex: 'Male',
  );

  // ------------------------------------------------------------ Doctors

  static DateTime _inMinutes(int m) => DateTime.now().add(Duration(minutes: m));

  static final doctors = <Doctor>[
    Doctor(
      id: 'doc_bello',
      name: 'Dr. Ibrahim Bello',
      specialty: 'General Practice',
      photoUrl: Img.drBello,
      qualifications: ['MBBS (Ibadan)', 'FWACP'],
      yearsExperience: 14,
      languages: ['English', 'Hausa', 'Pidgin'],
      rating: 4.9,
      reviewCount: 412,
      fee: 5000,
      isOnline: true,
      isVerified: true,
      licenceNumber: 'MDCN/R/48213',
      bio: 'Family physician focused on everyday illnesses, hypertension and diabetes care. '
          'Consults between hospital shifts and believes good care starts with listening.',
      gender: 'Male',
      nextAvailable: _inMinutes(4),
      consultCount: 1830,
    ),
    Doctor(
      id: 'doc_adaeze',
      name: 'Dr. Adaeze Nwosu',
      specialty: 'Paediatrics',
      photoUrl: Img.drAdaeze,
      qualifications: ['MBBS (UNN)', 'FMCPaed'],
      yearsExperience: 11,
      languages: ['English', 'Igbo'],
      rating: 4.8,
      reviewCount: 287,
      fee: 7000,
      isOnline: true,
      isVerified: true,
      licenceNumber: 'MDCN/R/51877',
      bio: 'Paediatrician helping parents through fevers, rashes, feeding and growth questions. '
          'Gentle with little ones, clear with parents.',
      gender: 'Female',
      nextAvailable: _inMinutes(12),
      consultCount: 960,
    ),
    Doctor(
      id: 'doc_okafor',
      name: 'Dr. Chidi Okafor',
      specialty: 'Cardiology',
      photoUrl: Img.drOkafor,
      qualifications: ['MBBS (Lagos)', 'FMCP', 'Cardiology fellowship'],
      yearsExperience: 18,
      languages: ['English', 'Igbo'],
      rating: 4.9,
      reviewCount: 198,
      fee: 15000,
      isOnline: false,
      isVerified: true,
      licenceNumber: 'MDCN/R/33019',
      bio: 'Consultant cardiologist. Blood pressure, palpitations, cholesterol and heart-health reviews.',
      gender: 'Male',
      nextAvailable: _inMinutes(180),
      consultCount: 640,
    ),
    Doctor(
      id: 'doc_fatima',
      name: 'Dr. Fatima Yusuf',
      specialty: 'Obstetrics & Gynaecology',
      photoUrl: Img.drFatima,
      qualifications: ['MBBS (ABU)', 'FWACS'],
      yearsExperience: 12,
      languages: ['English', 'Hausa'],
      rating: 4.7,
      reviewCount: 233,
      fee: 10000,
      isOnline: true,
      isVerified: true,
      licenceNumber: 'MDCN/R/45520',
      bio: "Women's health, pregnancy check-ins, family planning and menstrual concerns.",
      gender: 'Female',
      nextAvailable: _inMinutes(25),
      consultCount: 720,
    ),
    Doctor(
      id: 'doc_kunle',
      name: 'Dr. Kunle Adeyemi',
      specialty: 'Dermatology',
      photoUrl: Img.drKunle,
      qualifications: ['MBBS (OAU)', 'FMCP (Derm)'],
      yearsExperience: 9,
      languages: ['English', 'Yoruba'],
      rating: 4.6,
      reviewCount: 154,
      fee: 8000,
      isOnline: false,
      isVerified: true,
      licenceNumber: 'MDCN/R/57104',
      bio: 'Skin, hair and nail problems. Share clear photos and get a plan the same day.',
      gender: 'Male',
      nextAvailable: _inMinutes(95),
      consultCount: 410,
    ),
    Doctor(
      id: 'doc_nkechi',
      name: 'Dr. Nkechi Eze',
      specialty: 'Mental Health',
      photoUrl: Img.drNkechi,
      qualifications: ['MBBS (UNN)', 'FWACP (Psych)'],
      yearsExperience: 10,
      languages: ['English', 'Igbo', 'Pidgin'],
      rating: 4.9,
      reviewCount: 176,
      fee: 12000,
      isOnline: true,
      isVerified: true,
      licenceNumber: 'MDCN/R/49932',
      bio: 'Psychiatrist supporting anxiety, low mood, sleep and stress. Private, unhurried sessions.',
      gender: 'Female',
      nextAvailable: _inMinutes(40),
      consultCount: 530,
    ),
    Doctor(
      id: 'doc_emeka',
      name: 'Dr. Emeka Obi',
      specialty: 'General Practice',
      photoUrl: Img.drEmeka,
      qualifications: ['MBBS (Benin)'],
      yearsExperience: 6,
      languages: ['English', 'Pidgin'],
      rating: 4.7,
      reviewCount: 301,
      fee: 4000,
      isOnline: true,
      isVerified: true,
      licenceNumber: 'MDCN/R/60218',
      bio: 'GP for quick, practical advice on malaria, infections, aches and prescriptions.',
      gender: 'Male',
      nextAvailable: _inMinutes(2),
      consultCount: 1220,
    ),
    Doctor(
      id: 'doc_temi',
      name: 'Dr. Temi Alade',
      specialty: 'Ophthalmology',
      photoUrl: Img.drTemi,
      qualifications: ['MBBS (Ilorin)', 'FMCOph'],
      yearsExperience: 8,
      languages: ['English', 'Yoruba'],
      rating: 4.8,
      reviewCount: 92,
      fee: 9000,
      isOnline: false,
      isVerified: true,
      licenceNumber: 'MDCN/R/58841',
      bio: 'Eye specialist for red eyes, vision changes and screen strain.',
      gender: 'Female',
      nextAvailable: _inMinutes(300),
      consultCount: 260,
    ),
  ];

  static Doctor doctor(String id) => doctors.firstWhere((d) => d.id == id);

  static final reviews = <Review>[
    Review(author: 'Amaka O.', stars: 5, text: 'Spoke to the doctor in four minutes. Clear advice and a prescription.', date: DateTime.now().subtract(const Duration(days: 3))),
    Review(author: 'Tunde A.', stars: 5, text: 'Very patient with my daughter. Followed up the next day too.', date: DateTime.now().subtract(const Duration(days: 9))),
    Review(author: 'Bisi K.', stars: 4, text: 'Call dropped once but it reconnected straight away.', date: DateTime.now().subtract(const Duration(days: 15))),
    Review(author: 'Chinedu E.', stars: 5, text: 'Explained everything and sent me to the nearest pharmacy.', date: DateTime.now().subtract(const Duration(days: 21))),
  ];

  // ------------------------------------------------------------ Facilities

  static List<DayHours> _daily(int open, int close, {bool sunday = true}) => [
        for (var d = 1; d <= 7; d++)
          if (d != 7 || sunday) DayHours(d, open, close),
      ];

  static LatLngPoint _off(double northMeters, double eastMeters) =>
      LatLngPoint(origin.lat + northMeters / 111000, origin.lng + eastMeters / 110500);

  static final facilities = <Facility>[
    Facility(
      id: 'fac_greenlife',
      name: 'Greenleaf Pharmacy',
      category: FacilityCategory.pharmacy,
      location: _off(140, 210),
      address: '24 Herbert Macaulay Way, Yaba',
      landmark: 'Opposite Yaba Bus Stop',
      phone: '+2348012345001',
      services: ['Prescription filling', 'Blood pressure check', 'Malaria test', 'Vaccination'],
      rating: 4.8,
      reviewCount: 326,
      verification: VerificationStatus.verified,
      lastVerified: DateTime.now().subtract(const Duration(days: 12)),
      hours: _daily(7 * 60, 23 * 60),
      photos: [Img.pharmacy, Img.pharmacyShelf],
      paymentMethods: ['Cash', 'Card', 'Transfer'],
      licenceNumber: 'PCN/LAG/2201',
    ),
    Facility(
      id: 'fac_sabo_pharm',
      name: 'Sabo Care Pharmacy',
      category: FacilityCategory.pharmacy,
      location: _off(-180, -120),
      address: '3 Commercial Ave, Sabo, Yaba',
      landmark: 'Beside Sabo market gate',
      phone: '+2348012345002',
      services: ['Prescription filling', 'Health store', 'Baby care'],
      rating: 4.6,
      reviewCount: 188,
      verification: VerificationStatus.verified,
      lastVerified: DateTime.now().subtract(const Duration(days: 30)),
      is24h: true,
      photos: [Img.pharmacyShelf, Img.pills],
      paymentMethods: ['Cash', 'Card', 'Transfer', 'USSD'],
      licenceNumber: 'PCN/LAG/1874',
    ),
    Facility(
      id: 'fac_akoka_clinic',
      name: 'Akoka Family Clinic',
      category: FacilityCategory.clinic,
      location: _off(260, -90),
      address: '12 Akoka Road, Yaba',
      phone: '+2348012345003',
      services: ['GP consultation', 'Malaria test', 'Antenatal', 'Vaccination'],
      rating: 4.5,
      reviewCount: 142,
      verification: VerificationStatus.verified,
      lastVerified: DateTime.now().subtract(const Duration(days: 44)),
      hours: _daily(8 * 60, 20 * 60, sunday: false),
      photos: [Img.clinic, Img.consult],
      paymentMethods: ['Cash', 'Card', 'HMO'],
    ),
    Facility(
      id: 'fac_lab_yaba',
      name: 'ClearPath Diagnostics',
      category: FacilityCategory.lab,
      location: _off(-240, 230),
      address: '7 Montgomery Road, Yaba',
      phone: '+2348012345004',
      services: ['Full blood count', 'Malaria test', 'X-ray', 'Ultrasound', 'COVID test'],
      rating: 4.7,
      reviewCount: 209,
      verification: VerificationStatus.verified,
      lastVerified: DateTime.now().subtract(const Duration(days: 20)),
      hours: _daily(7 * 60, 19 * 60),
      photos: [Img.lab, Img.labTubes],
      paymentMethods: ['Cash', 'Card', 'HMO'],
    ),
    Facility(
      id: 'fac_yaba_general',
      name: 'Yaba General Hospital',
      category: FacilityCategory.hospital,
      location: _off(620, 480),
      address: '1 Hospital Road, Yaba',
      landmark: 'Near Tejuosho Market',
      phone: '+2348012345005',
      services: ['Emergency', 'Surgery', 'Maternity', 'X-ray', 'Pharmacy'],
      rating: 4.3,
      reviewCount: 512,
      verification: VerificationStatus.verified,
      lastVerified: DateTime.now().subtract(const Duration(days: 8)),
      is24h: true,
      isEmergencyCapable: true,
      photos: [Img.hospital, Img.hospitalHall, Img.ward],
      paymentMethods: ['Cash', 'Card', 'HMO'],
    ),
    Facility(
      id: 'fac_harmony',
      name: 'Harmony Specialist Hospital',
      category: FacilityCategory.hospital,
      location: _off(-1100, 900),
      address: '45 Ikorodu Road, Fadeyi',
      phone: '+2348012345006',
      services: ['Emergency', 'Cardiology', 'ICU', 'Imaging', 'Paediatrics'],
      rating: 4.6,
      reviewCount: 388,
      verification: VerificationStatus.verified,
      lastVerified: DateTime.now().subtract(const Duration(days: 15)),
      is24h: true,
      isEmergencyCapable: true,
      photos: [Img.hospitalHall, Img.ward],
      paymentMethods: ['Card', 'Transfer', 'HMO'],
    ),
    Facility(
      id: 'fac_smile',
      name: 'Bright Smile Dental',
      category: FacilityCategory.dentist,
      location: _off(310, 300),
      address: '18 Alagomeji Street, Yaba',
      phone: '+2348012345007',
      services: ['Check-up', 'Cleaning', 'Fillings', 'Extraction'],
      rating: 4.7,
      reviewCount: 97,
      verification: VerificationStatus.verified,
      lastVerified: DateTime.now().subtract(const Duration(days: 60)),
      hours: _daily(9 * 60, 18 * 60, sunday: false),
      photos: [Img.dentist],
      paymentMethods: ['Cash', 'Card'],
    ),
    Facility(
      id: 'fac_eye',
      name: 'ClearView Eye Centre',
      category: FacilityCategory.eye,
      location: _off(-520, -410),
      address: '22 Ojuelegba Road, Surulere',
      phone: '+2348012345008',
      services: ['Eye test', 'Glasses', 'Glaucoma screening'],
      rating: 4.5,
      reviewCount: 64,
      verification: VerificationStatus.pending,
      lastVerified: DateTime.now().subtract(const Duration(days: 120)),
      hours: _daily(9 * 60, 17 * 60, sunday: false),
      photos: [Img.eye],
      paymentMethods: ['Cash', 'Card'],
    ),
    Facility(
      id: 'fac_corner_chem',
      name: 'Corner Chemist',
      category: FacilityCategory.pharmacy,
      location: _off(90, -260),
      address: '5 Tokunbo Street, Yaba',
      phone: '+2348012345009',
      services: ['Prescription filling', 'Health store'],
      rating: 4.0,
      reviewCount: 31,
      verification: VerificationStatus.unverified,
      lastVerified: DateTime.now().subtract(const Duration(days: 210)),
      hours: _daily(8 * 60, 21 * 60),
      photos: [Img.pills],
      paymentMethods: ['Cash', 'Transfer'],
    ),
    Facility(
      id: 'fac_mother',
      name: 'Little Steps Maternity & Children',
      category: FacilityCategory.maternity,
      location: _off(780, -350),
      address: '31 Iwaya Road, Onike',
      phone: '+2348012345010',
      services: ['Antenatal', 'Delivery', 'Immunisation', 'Paediatric clinic'],
      rating: 4.8,
      reviewCount: 143,
      verification: VerificationStatus.verified,
      lastVerified: DateTime.now().subtract(const Duration(days: 25)),
      is24h: true,
      photos: [Img.care, Img.ward],
      paymentMethods: ['Cash', 'Card', 'HMO'],
    ),
    Facility(
      id: 'fac_mind',
      name: 'Serenity Mental Wellness Centre',
      category: FacilityCategory.mentalHealth,
      location: _off(-860, 120),
      address: '9 Adekunle Fajuyi Way, Ebute Metta',
      phone: '+2348012345011',
      services: ['Counselling', 'Psychiatry', 'Support groups'],
      rating: 4.9,
      reviewCount: 58,
      verification: VerificationStatus.verified,
      lastVerified: DateTime.now().subtract(const Duration(days: 40)),
      hours: _daily(9 * 60, 18 * 60, sunday: false),
      photos: [Img.consult],
      paymentMethods: ['Card', 'Transfer'],
    ),
    Facility(
      id: 'fac_physio',
      name: 'MoveWell Physiotherapy',
      category: FacilityCategory.physio,
      location: _off(450, 700),
      address: '14 Borno Way, Ebute Metta',
      phone: '+2348012345012',
      services: ['Sports injury', 'Back pain', 'Rehabilitation'],
      rating: 4.6,
      reviewCount: 44,
      verification: VerificationStatus.verified,
      lastVerified: DateTime.now().subtract(const Duration(days: 33)),
      hours: _daily(8 * 60, 19 * 60, sunday: false),
      photos: [Img.care],
      paymentMethods: ['Cash', 'Card'],
    ),
    Facility(
      id: 'fac_er_24',
      name: 'Lifeline 24h Emergency Clinic',
      category: FacilityCategory.emergency,
      location: _off(-380, 520),
      address: '2 Murtala Muhammed Way, Yaba',
      landmark: 'By Jibowu bus stop',
      phone: '+2348012345013',
      services: ['Emergency', 'Ambulance bay', 'Trauma', 'Resuscitation'],
      rating: 4.7,
      reviewCount: 221,
      verification: VerificationStatus.verified,
      lastVerified: DateTime.now().subtract(const Duration(days: 5)),
      is24h: true,
      isEmergencyCapable: true,
      photos: [Img.hospital, Img.ward],
      paymentMethods: ['Cash', 'Card', 'HMO'],
    ),
    Facility(
      id: 'fac_alpha_pharm',
      name: 'Northgate Pharmacy',
      category: FacilityCategory.pharmacy,
      location: _off(900, 220),
      address: '61 Murtala Muhammed Way, Ebute Metta',
      phone: '+2348012345014',
      services: ['Prescription filling', 'Vaccination', 'Diabetes supplies'],
      rating: 4.5,
      reviewCount: 120,
      verification: VerificationStatus.verified,
      lastVerified: DateTime.now().subtract(const Duration(days: 18)),
      hours: _daily(8 * 60, 22 * 60),
      photos: [Img.pharmacy],
      paymentMethods: ['Cash', 'Card', 'Transfer'],
    ),
    Facility(
      id: 'fac_hb_pharm',
      name: 'HealthBridge Pharmacy',
      category: FacilityCategory.pharmacy,
      location: _off(-650, -700),
      address: '40 Ojuelegba Road, Surulere',
      phone: '+2348012345015',
      services: ['Prescription filling', 'Blood pressure check'],
      rating: 4.4,
      reviewCount: 77,
      verification: VerificationStatus.verified,
      lastVerified: DateTime.now().subtract(const Duration(days: 52)),
      hours: _daily(8 * 60, 26 * 60), // runs past midnight
      photos: [Img.pharmacyShelf],
      paymentMethods: ['Cash', 'Card'],
      routable: false,
    ),
    Facility(
      id: 'fac_gym',
      name: 'Pulse Fitness Yaba',
      category: FacilityCategory.gym,
      location: _off(200, 380),
      address: '10 Commercial Ave, Yaba',
      phone: '+2348012345016',
      services: ['Gym', 'Classes', 'Personal training'],
      rating: 4.5,
      reviewCount: 210,
      verification: VerificationStatus.verified,
      lastVerified: DateTime.now().subtract(const Duration(days: 28)),
      hours: _daily(6 * 60, 22 * 60),
      photos: [Img.gym],
      paymentMethods: ['Card', 'Transfer'],
    ),
    Facility(
      id: 'fac_spa',
      name: 'Oasis Spa & Wellness',
      category: FacilityCategory.spa,
      location: _off(-300, 640),
      address: '4 Jibowu Street, Yaba',
      phone: '+2348012345017',
      services: ['Massage', 'Sauna', 'Wellness'],
      rating: 4.3,
      reviewCount: 39,
      verification: VerificationStatus.unverified,
      lastVerified: DateTime.now().subtract(const Duration(days: 150)),
      hours: _daily(10 * 60, 20 * 60),
      photos: [Img.care],
      paymentMethods: ['Card'],
    ),
    Facility(
      id: 'fac_suspended',
      name: 'QuickCure Medicine Store',
      category: FacilityCategory.pharmacy,
      location: _off(60, 60),
      address: '1 Unknown Lane, Yaba',
      phone: '+2348012345018',
      services: ['Prescription filling'],
      rating: 2.1,
      reviewCount: 12,
      verification: VerificationStatus.suspended,
      lastVerified: DateTime.now().subtract(const Duration(days: 300)),
      hours: _daily(8 * 60, 20 * 60),
      photos: [Img.pills],
    ),
  ];

  // ------------------------------------------------------------ Triage

  static const symptoms = <Symptom>[
    Symptom('fever', 'Fever', Icons.thermostat_rounded),
    Symptom('headache', 'Headache', Icons.face_rounded),
    Symptom('cough', 'Cough / cold', Icons.air_rounded),
    Symptom('stomach', 'Stomach pain', Icons.sick_rounded),
    Symptom('diarrhoea', 'Diarrhoea / vomiting', Icons.water_drop_rounded),
    Symptom('rash', 'Skin rash', Icons.back_hand_rounded),
    Symptom('malaria', 'Malaria symptoms', Icons.bug_report_rounded),
    Symptom('period', 'Period / pregnancy', Icons.pregnant_woman_rounded),
    Symptom('anxiety', 'Stress / low mood', Icons.self_improvement_rounded),
    Symptom('eye', 'Eye problem', Icons.visibility_rounded),
    Symptom('chest_pain', 'Chest pain', Icons.monitor_heart_rounded, isRedFlag: true),
    Symptom('breathing', 'Difficulty breathing', Icons.air_rounded, isRedFlag: true),
    Symptom('bleeding', 'Heavy bleeding', Icons.bloodtype_rounded, isRedFlag: true),
    Symptom('stroke', 'Face drooping / weak arm / slurred speech', Icons.psychology_alt_rounded, isRedFlag: true),
    Symptom('suicidal', 'Thoughts of harming myself', Icons.health_and_safety_rounded, isRedFlag: true),
  ];

  /// Free-text keywords that also trigger red-flag rules.
  static const redFlagKeywords = {
    'chest pain': 'RF_CHEST',
    "can't breathe": 'RF_BREATHING',
    'cannot breathe': 'RF_BREATHING',
    'unconscious': 'RF_UNCONSCIOUS',
    'seizure': 'RF_SEIZURE',
    'bleeding heavily': 'RF_BLEEDING',
    'suicide': 'RF_SUICIDE',
    'kill myself': 'RF_SUICIDE',
  };

  static const redFlagGuidance = {
    'RF_CHEST': [
      'Stop any activity and sit upright.',
      'Call 112 or go to the nearest emergency facility now.',
      'If not allergic, chew one 300 mg aspirin while you wait.',
    ],
    'RF_BREATHING': [
      'Sit upright and loosen tight clothing.',
      'Use your inhaler if you have one.',
      'Call 112 or go to the nearest emergency facility now.',
    ],
    'RF_BLEEDING': [
      'Apply firm, direct pressure with a clean cloth.',
      'Keep the injured area raised if possible.',
      'Go to the nearest emergency facility now.',
    ],
    'RF_STROKE': [
      'Note the time symptoms started.',
      'Do not give food or drink.',
      'Call 112 immediately – every minute matters.',
    ],
    'RF_SUICIDE': [
      'You are not alone. Stay with someone you trust.',
      'Call 112 or the Lagos mental-health line: 0800 800 2000.',
      'Remove anything you could use to harm yourself.',
    ],
  };

  static const symptomSpecialty = {
    'rash': 'Dermatology',
    'period': 'Obstetrics & Gynaecology',
    'anxiety': 'Mental Health',
    'eye': 'Ophthalmology',
  };

  // ------------------------------------------------------------ Patient records

  static final healthProfile = HealthProfile(
    bloodGroup: 'O+',
    genotype: 'AA',
    allergies: const [
      Allergy(substance: 'Penicillin', reaction: 'Hives and swelling', severity: 'severe', drugGroup: 'penicillin'),
      Allergy(substance: 'Sulfa drugs', reaction: 'Rash', severity: 'moderate', drugGroup: 'sulfonamide'),
    ],
    conditions: const ['Mild asthma'],
    medications: const ['Salbutamol inhaler (as needed)'],
    vitals: [
      Vital(label: 'Blood pressure', value: '118/76', unit: 'mmHg', recordedAt: DateTime.now().subtract(const Duration(days: 4)), icon: Icons.favorite_rounded),
      Vital(label: 'Heart rate', value: '72', unit: 'bpm', recordedAt: DateTime.now().subtract(const Duration(days: 4)), icon: Icons.monitor_heart_rounded),
      Vital(label: 'Weight', value: '64', unit: 'kg', recordedAt: DateTime.now().subtract(const Duration(days: 14)), icon: Icons.monitor_weight_rounded),
      Vital(label: 'Blood sugar', value: '5.2', unit: 'mmol/L', recordedAt: DateTime.now().subtract(const Duration(days: 30)), icon: Icons.water_drop_rounded),
    ],
    documents: [
      MedicalDocument(id: 'doc1', title: 'Full blood count', type: 'Lab result', date: DateTime.now().subtract(const Duration(days: 30)), source: 'ClearPath Diagnostics'),
      MedicalDocument(id: 'doc2', title: 'Chest X-ray report', type: 'Imaging', date: DateTime.now().subtract(const Duration(days: 120)), source: 'Yaba General Hospital'),
      MedicalDocument(id: 'doc3', title: 'COVID-19 vaccination card', type: 'Certificate', date: DateTime.now().subtract(const Duration(days: 400))),
    ],
  );

  static final family = <FamilyMember>[
    FamilyMember(id: 'fam_1', name: 'Chidera Obi', relation: 'Son', age: 6, avatarUrl: null),
    FamilyMember(id: 'fam_2', name: 'Ngozi Obi', relation: 'Mother', age: 63, avatarUrl: Img.ngozi),
  ];

  static const emergencyContacts = <EmergencyContact>[
    EmergencyContact(name: 'Tunde Obi', phone: '+2348039876543', relation: 'Spouse'),
    EmergencyContact(name: 'Ngozi Obi', phone: '+2348021112233', relation: 'Mother'),
  ];

  static final notifications = <AppNotification>[
    AppNotification(id: 'n1', title: 'Appointment tomorrow', body: 'Video consult with Dr. Adaeze Nwosu at 10:00am.', createdAt: DateTime.now().subtract(const Duration(hours: 2)), kind: NotificationKind.appointment),
    AppNotification(id: 'n2', title: 'Prescription ready', body: 'Dr. Ibrahim Bello issued a prescription. 5 pharmacies near you are open.', createdAt: DateTime.now().subtract(const Duration(days: 2)), kind: NotificationKind.prescription, isRead: true),
    AppNotification(id: 'n3', title: 'Wallet top-up successful', body: '₦10,000 added to your wallet.', createdAt: DateTime.now().subtract(const Duration(days: 5)), kind: NotificationKind.payment, isRead: true),
  ];

  static final tips = <HealthTip>[
    HealthTip(title: 'Malaria season: sleep under a treated net', body: 'Most bites happen between dusk and dawn. Nets cut malaria cases by half.', imageUrl: Img.care, tag: 'Prevention'),
    HealthTip(title: 'Know your numbers', body: 'Check your blood pressure at a pharmacy every 3 months – it is free at most.', imageUrl: Img.heart, tag: 'Heart health'),
    HealthTip(title: 'Finish your antibiotics', body: 'Stopping early helps resistant bacteria survive.', imageUrl: Img.pills, tag: 'Medication'),
  ];

  // ------------------------------------------------------------ Prescriptions & history

  static final prescriptions = <Prescription>[
    Prescription(
      id: 'rx_001',
      code: 'CN-RX-7Q4K2',
      doctorName: 'Dr. Ibrahim Bello',
      doctorLicence: 'MDCN/R/48213',
      patientName: 'Amaka Obi',
      issuedAt: DateTime.now().subtract(const Duration(days: 1)),
      consultationId: 'con_001',
      diagnosis: 'Uncomplicated malaria',
      signature: 'sig_a81f9c',
      items: const [
        PrescriptionItem(drug: 'Artemether/Lumefantrine 80/480mg', dose: '1 tablet', frequency: 'Twice daily', durationDays: 3, instructions: 'Take with food'),
        PrescriptionItem(drug: 'Paracetamol 500mg', dose: '2 tablets', frequency: 'Every 8 hours as needed', durationDays: 3),
      ],
    ),
    Prescription(
      id: 'rx_000',
      code: 'CN-RX-3M9P1',
      doctorName: 'Dr. Emeka Obi',
      doctorLicence: 'MDCN/R/60218',
      patientName: 'Amaka Obi',
      issuedAt: DateTime.now().subtract(const Duration(days: 47)),
      consultationId: 'con_000',
      diagnosis: 'Allergic rhinitis',
      signature: 'sig_19bd02',
      items: const [
        PrescriptionItem(drug: 'Loratadine 10mg', dose: '1 tablet', frequency: 'Once daily', durationDays: 14),
      ],
    ),
  ];

  static final consultations = <Consultation>[
    Consultation(
      id: 'con_001',
      doctor: doctors[0],
      channel: ConsultChannel.video,
      status: ConsultationStatus.completed,
      startedAt: DateTime.now().subtract(const Duration(days: 1, minutes: 20)),
      endedAt: DateTime.now().subtract(const Duration(days: 1)),
      reason: 'Fever, headache and body aches for 2 days',
      summary: 'Likely uncomplicated malaria. Start ACT, rest and hydrate. Get a malaria test if fever persists beyond 48 hours.',
      prescriptionId: 'rx_001',
      rating: 5,
      followUpUntil: DateTime.now().add(const Duration(hours: 48)),
    ),
    Consultation(
      id: 'con_000',
      doctor: doctors[6],
      channel: ConsultChannel.chat,
      status: ConsultationStatus.completed,
      startedAt: DateTime.now().subtract(const Duration(days: 47)),
      endedAt: DateTime.now().subtract(const Duration(days: 47)),
      reason: 'Sneezing and itchy eyes',
      summary: 'Allergic rhinitis. Antihistamine for two weeks, avoid dust triggers.',
      prescriptionId: 'rx_000',
      rating: 4,
    ),
  ];

  static List<Appointment> appointments() => [
        Appointment(
          id: 'apt_1',
          doctor: doctors[1],
          start: DateTime.now().add(const Duration(days: 1)).copyWith(hour: 10, minute: 0),
          channel: ConsultChannel.video,
          status: AppointmentStatus.confirmed,
          fee: doctors[1].fee,
          reason: "Chidera's follow-up – cough",
          patientName: 'Chidera Obi',
        ),
        Appointment(
          id: 'apt_2',
          doctor: doctors[2],
          start: DateTime.now().add(const Duration(days: 5)).copyWith(hour: 15, minute: 30),
          channel: ConsultChannel.audio,
          status: AppointmentStatus.booked,
          fee: doctors[2].fee,
          reason: 'Blood pressure review for Mum',
          patientName: 'Ngozi Obi',
        ),
        Appointment(
          id: 'apt_0',
          doctor: doctors[0],
          start: DateTime.now().subtract(const Duration(days: 1)),
          channel: ConsultChannel.video,
          status: AppointmentStatus.completed,
          fee: doctors[0].fee,
          reason: 'Fever and headache',
        ),
      ];

  static final walletTransactions = <WalletTransaction>[
    WalletTransaction(id: 't1', title: 'Consult – Dr. Ibrahim Bello', amount: 5000, date: DateTime.now().subtract(const Duration(days: 1)), type: TransactionType.debit),
    WalletTransaction(id: 't2', title: 'Wallet top-up (card)', amount: 10000, date: DateTime.now().subtract(const Duration(days: 5)), type: TransactionType.credit),
    WalletTransaction(id: 't3', title: 'Refund – dropped call credit', amount: 2000, date: DateTime.now().subtract(const Duration(days: 20)), type: TransactionType.refund),
    WalletTransaction(id: 't4', title: 'Consult – Dr. Emeka Obi', amount: 4000, date: DateTime.now().subtract(const Duration(days: 47)), type: TransactionType.debit),
  ];

  static const plans = <SubscriptionPlan>[
    SubscriptionPlan(id: 'payg', name: 'Pay as you go', pricePerMonth: 0, includedConsults: 0, members: 1, perks: ['From ₦4,000 per consult', 'Nearby search always free', '72h free follow-up chat']),
    SubscriptionPlan(id: 'individual', name: 'Individual', pricePerMonth: 7500, includedConsults: 2, members: 1, perks: ['2 consults every month', 'Priority queue', 'Medication reminders']),
    SubscriptionPlan(id: 'family', name: 'Family', pricePerMonth: 18000, includedConsults: 6, members: 6, perks: ['Up to 6 people', '6 consults every month', 'Shared health records', 'Priority queue']),
  ];

  // ------------------------------------------------------------ Doctor practice

  static final drugs = <Drug>[
    const Drug(id: 'd1', name: 'Amoxicillin', strength: '500mg capsule', drugClass: 'Penicillin antibiotic', allergyGroup: 'penicillin', defaultDose: '1 capsule', defaultFrequency: 'Three times daily'),
    const Drug(id: 'd2', name: 'Amoxicillin/Clavulanate', strength: '625mg tablet', drugClass: 'Penicillin antibiotic', allergyGroup: 'penicillin', defaultDose: '1 tablet', defaultFrequency: 'Twice daily'),
    const Drug(id: 'd3', name: 'Azithromycin', strength: '500mg tablet', drugClass: 'Macrolide antibiotic', defaultDose: '1 tablet', defaultFrequency: 'Once daily'),
    const Drug(id: 'd4', name: 'Paracetamol', strength: '500mg tablet', drugClass: 'Analgesic', defaultDose: '2 tablets', defaultFrequency: 'Every 8 hours as needed'),
    const Drug(id: 'd5', name: 'Ibuprofen', strength: '400mg tablet', drugClass: 'NSAID', interactsWith: ['lisinopril', 'warfarin', 'aspirin'], defaultDose: '1 tablet', defaultFrequency: 'Three times daily after food'),
    const Drug(id: 'd6', name: 'Artemether/Lumefantrine', strength: '80/480mg tablet', drugClass: 'Antimalarial', defaultDose: '1 tablet', defaultFrequency: 'Twice daily'),
    const Drug(id: 'd7', name: 'Co-trimoxazole', strength: '960mg tablet', drugClass: 'Sulfonamide antibiotic', allergyGroup: 'sulfonamide', interactsWith: ['warfarin'], defaultDose: '1 tablet', defaultFrequency: 'Twice daily'),
    const Drug(id: 'd8', name: 'Loratadine', strength: '10mg tablet', drugClass: 'Antihistamine', defaultDose: '1 tablet', defaultFrequency: 'Once daily'),
    const Drug(id: 'd9', name: 'Metformin', strength: '500mg tablet', drugClass: 'Antidiabetic', defaultDose: '1 tablet', defaultFrequency: 'Twice daily with meals'),
    const Drug(id: 'd10', name: 'Lisinopril', strength: '10mg tablet', drugClass: 'ACE inhibitor', interactsWith: ['ibuprofen'], defaultDose: '1 tablet', defaultFrequency: 'Once daily'),
    const Drug(id: 'd11', name: 'Omeprazole', strength: '20mg capsule', drugClass: 'Proton pump inhibitor', defaultDose: '1 capsule', defaultFrequency: 'Once daily before breakfast'),
    const Drug(id: 'd12', name: 'Oral rehydration salts', strength: 'Sachet', drugClass: 'Electrolyte', defaultDose: '1 sachet in 1L water', defaultFrequency: 'Sip after each loose stool'),
    const Drug(id: 'd13', name: 'Salbutamol inhaler', strength: '100mcg/dose', drugClass: 'Bronchodilator', defaultDose: '2 puffs', defaultFrequency: 'As needed'),
    const Drug(id: 'd14', name: 'Ciprofloxacin', strength: '500mg tablet', drugClass: 'Fluoroquinolone antibiotic', defaultDose: '1 tablet', defaultFrequency: 'Twice daily'),
  ];

  static final requestPool = <ConsultRequest>[
    ConsultRequest(
      id: 'req_1',
      patientName: 'Amaka Obi',
      patientAge: 29,
      patientSex: 'Female',
      symptoms: ['Fever', 'Sore throat'],
      triageSummary: 'Fever 38.6°C for 2 days, painful swallowing, no breathing difficulty. Known penicillin allergy.',
      channel: ConsultChannel.video,
      fee: 5000,
      receivedAt: DateTime.now(),
      patientPhotoUrl: Img.amaka,
    ),
    ConsultRequest(
      id: 'req_2',
      patientName: 'Tunde Adebayo',
      patientAge: 38,
      patientSex: 'Male',
      symptoms: ['Headache', 'High blood pressure'],
      triageSummary: 'Throbbing headache since morning, home BP 150/95. Takes lisinopril 10mg daily.',
      channel: ConsultChannel.audio,
      fee: 5000,
      receivedAt: DateTime.now(),
      patientPhotoUrl: Img.tunde,
    ),
    ConsultRequest(
      id: 'req_3',
      patientName: 'Bisi Kolawole',
      patientAge: 26,
      patientSex: 'Female',
      symptoms: ['Diarrhoea', 'Stomach cramps'],
      triageSummary: 'Loose stools x5 since last night after street food. Drinking fluids, no blood in stool.',
      channel: ConsultChannel.chat,
      fee: 5000,
      receivedAt: DateTime.now(),
      patientPhotoUrl: Img.bisi,
    ),
  ];

  static final Map<String, PatientChart> charts = {
    'req_1': PatientChart(
      patientId: 'usr_amaka',
      name: 'Amaka Obi',
      age: 29,
      sex: 'Female',
      bloodGroup: 'O+',
      photoUrl: Img.amaka,
      allergies: healthProfile.allergies,
      conditions: const ['Mild asthma'],
      currentMedications: const ['Salbutamol inhaler'],
      pastConsults: const ['Uncomplicated malaria · yesterday', 'Allergic rhinitis · 7 weeks ago'],
    ),
    'req_2': PatientChart(
      patientId: 'usr_tunde',
      name: 'Tunde Adebayo',
      age: 38,
      sex: 'Male',
      bloodGroup: 'A+',
      photoUrl: Img.tunde,
      allergies: const [],
      conditions: const ['Hypertension'],
      currentMedications: const ['Lisinopril'],
      pastConsults: const ['BP review · 3 months ago'],
    ),
    'req_3': PatientChart(
      patientId: 'usr_bisi',
      name: 'Bisi Kolawole',
      age: 26,
      sex: 'Female',
      bloodGroup: 'B+',
      photoUrl: Img.bisi,
      allergies: const [Allergy(substance: 'Sulfa drugs', reaction: 'Rash', severity: 'moderate', drugGroup: 'sulfonamide')],
      conditions: const [],
      currentMedications: const [],
      pastConsults: const [],
    ),
  };

  static List<EarningEntry> earningEntries() {
    final now = DateTime.now();
    final names = ['Amaka Obi', 'Tunde Adebayo', 'Kemi Bankole', 'Chinedu Eze', 'Bisi Kolawole', 'Femi Ojo', 'Halima Musa', 'Segun Ade', 'Ijeoma Uche', 'Yemi Lawal'];
    return [
      for (var i = 0; i < 18; i++)
        EarningEntry(
          consultationId: 'con_e$i',
          patientName: names[i % names.length],
          date: now.subtract(Duration(hours: i * 9 + 1)),
          fee: i % 4 == 0 ? 7000 : 5000,
          commissionRate: 0.15,
          channel: ConsultChannel.values[i % 3],
        ),
    ];
  }

  static final payouts = <Payout>[
    Payout(id: 'po_3', amount: 42500, requestedAt: DateTime.now().subtract(const Duration(days: 7)), status: PayoutStatus.paid, bank: 'GTBank ••••4821'),
    Payout(id: 'po_2', amount: 38250, requestedAt: DateTime.now().subtract(const Duration(days: 14)), status: PayoutStatus.paid, bank: 'GTBank ••••4821'),
  ];

  static final patients = <PatientSummary>[
    PatientSummary(id: 'p1', name: 'Amaka Obi', age: 29, sex: 'F', lastConsult: DateTime.now().subtract(const Duration(days: 1)), lastReason: 'Malaria', photoUrl: Img.amaka, followUpDue: DateTime.now().add(const Duration(days: 2))),
    PatientSummary(id: 'p2', name: 'Tunde Adebayo', age: 38, sex: 'M', lastConsult: DateTime.now().subtract(const Duration(days: 4)), lastReason: 'Hypertension review', photoUrl: Img.tunde),
    PatientSummary(id: 'p3', name: 'Kemi Bankole', age: 33, sex: 'F', lastConsult: DateTime.now().subtract(const Duration(days: 6)), lastReason: 'Migraine', photoUrl: Img.kemi, followUpDue: DateTime.now().add(const Duration(days: 1))),
    PatientSummary(id: 'p4', name: 'Chinedu Eze', age: 45, sex: 'M', lastConsult: DateTime.now().subtract(const Duration(days: 12)), lastReason: 'Type 2 diabetes', photoUrl: Img.chinedu),
    PatientSummary(id: 'p5', name: 'Bisi Kolawole', age: 26, sex: 'F', lastConsult: DateTime.now().subtract(const Duration(days: 20)), lastReason: 'Gastroenteritis', photoUrl: Img.bisi),
  ];

  static List<Appointment> doctorSchedule(DateTime day) {
    final base = DateTime(day.year, day.month, day.day);
    final names = ['Kemi Bankole', 'Chinedu Eze', 'Halima Musa', 'Segun Ade'];
    final reasons = ['Migraine follow-up', 'Diabetes review', 'Cough for 1 week', 'Back pain'];
    return [
      for (var i = 0; i < 4; i++)
        Appointment(
          id: 'sch_${day.day}_$i',
          doctor: doctors[0],
          start: base.add(Duration(hours: 9 + i * 2, minutes: i.isEven ? 0 : 30)),
          channel: ConsultChannel.values[(i + day.day) % 3],
          status: base.add(Duration(hours: 9 + i * 2)).isBefore(DateTime.now())
              ? AppointmentStatus.completed
              : AppointmentStatus.confirmed,
          fee: 5000,
          reason: reasons[i],
          patientName: names[(i + day.weekday) % names.length],
        ),
    ];
  }

  static const availability = <AvailabilityBlock>[
    AvailabilityBlock(weekday: 1, startMinute: 18 * 60, endMinute: 22 * 60),
    AvailabilityBlock(weekday: 2, startMinute: 18 * 60, endMinute: 22 * 60),
    AvailabilityBlock(weekday: 3, startMinute: 9 * 60, endMinute: 13 * 60),
    AvailabilityBlock(weekday: 4, startMinute: 18 * 60, endMinute: 22 * 60),
    AvailabilityBlock(weekday: 6, startMinute: 10 * 60, endMinute: 16 * 60),
  ];

  static const lagosPlaces = [
    ('Yaba', 'Lagos Mainland', LatLngPoint(6.5095, 3.3711)),
    ('Surulere', 'Lagos Mainland', LatLngPoint(6.5000, 3.3580)),
    ('Ikeja GRA', 'Ikeja', LatLngPoint(6.5790, 3.3500)),
    ('Lekki Phase 1', 'Eti-Osa', LatLngPoint(6.4470, 3.4730)),
    ('Victoria Island', 'Eti-Osa', LatLngPoint(6.4281, 3.4219)),
    ('Ebute Metta', 'Lagos Mainland', LatLngPoint(6.4870, 3.3800)),
    ('Wuse 2', 'Abuja', LatLngPoint(9.0790, 7.4700)),
  ];
}
