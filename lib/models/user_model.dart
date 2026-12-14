import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String? phoneNumber;
  final String? photoUrl;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? bloodType;
  final String? pacemakerModel;
  final DateTime? implantDate;
  final List<EmergencyContact> emergencyContacts;
  final HealthInsurance? healthInsurance;
  final List<String> allergies;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.phoneNumber,
    this.photoUrl,
    this.dateOfBirth,
    this.gender,
    this.bloodType,
    this.pacemakerModel,
    this.implantDate,
    this.emergencyContacts = const [],
    this.healthInsurance,
    this.allergies = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      phoneNumber: data['phoneNumber'],
      photoUrl: data['photoUrl'],
      dateOfBirth: data['dateOfBirth'] != null
          ? (data['dateOfBirth'] as Timestamp).toDate()
          : null,
      gender: data['gender'],
      bloodType: data['bloodType'],
      pacemakerModel: data['pacemakerModel'],
      implantDate: data['implantDate'] != null
          ? (data['implantDate'] as Timestamp).toDate()
          : null,
      emergencyContacts: (data['emergencyContacts'] as List<dynamic>?)
              ?.map((e) => EmergencyContact.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      healthInsurance: data['healthInsurance'] != null
          ? HealthInsurance.fromMap(data['healthInsurance'] as Map<String, dynamic>)
          : null,
      allergies: (data['allergies'] as List<dynamic>?)?.cast<String>() ?? [],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'photoUrl': photoUrl,
      'dateOfBirth': dateOfBirth != null ? Timestamp.fromDate(dateOfBirth!) : null,
      'gender': gender,
      'bloodType': bloodType,
      'pacemakerModel': pacemakerModel,
      'implantDate': implantDate != null ? Timestamp.fromDate(implantDate!) : null,
      'emergencyContacts': emergencyContacts.map((e) => e.toMap()).toList(),
      'healthInsurance': healthInsurance?.toMap(),
      'allergies': allergies,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phoneNumber,
    String? photoUrl,
    DateTime? dateOfBirth,
    String? gender,
    String? bloodType,
    String? pacemakerModel,
    DateTime? implantDate,
    List<EmergencyContact>? emergencyContacts,
    HealthInsurance? healthInsurance,
    List<String>? allergies,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      bloodType: bloodType ?? this.bloodType,
      pacemakerModel: pacemakerModel ?? this.pacemakerModel,
      implantDate: implantDate ?? this.implantDate,
      emergencyContacts: emergencyContacts ?? this.emergencyContacts,
      healthInsurance: healthInsurance ?? this.healthInsurance,
      allergies: allergies ?? this.allergies,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get firstName => fullName.split(' ').first;
  
  int? get age {
    if (dateOfBirth == null) return null;
    final now = DateTime.now();
    int age = now.year - dateOfBirth!.year;
    if (now.month < dateOfBirth!.month ||
        (now.month == dateOfBirth!.month && now.day < dateOfBirth!.day)) {
      age--;
    }
    return age;
  }
}

class EmergencyContact {
  final String name;
  final String phoneNumber;
  final String relationship;
  final String? photoUrl;

  const EmergencyContact({
    required this.name,
    required this.phoneNumber,
    required this.relationship,
    this.photoUrl,
  });

  factory EmergencyContact.fromMap(Map<String, dynamic> map) {
    return EmergencyContact(
      name: map['name'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      relationship: map['relationship'] ?? '',
      photoUrl: map['photoUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phoneNumber': phoneNumber,
      'relationship': relationship,
      'photoUrl': photoUrl,
    };
  }
}

class HealthInsurance {
  final String provider;
  final String policyNumber;
  final String? groupNumber;
  final DateTime? expiryDate;

  const HealthInsurance({
    required this.provider,
    required this.policyNumber,
    this.groupNumber,
    this.expiryDate,
  });

  factory HealthInsurance.fromMap(Map<String, dynamic> map) {
    return HealthInsurance(
      provider: map['provider'] ?? '',
      policyNumber: map['policyNumber'] ?? '',
      groupNumber: map['groupNumber'],
      expiryDate: map['expiryDate'] != null
          ? (map['expiryDate'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'provider': provider,
      'policyNumber': policyNumber,
      'groupNumber': groupNumber,
      'expiryDate': expiryDate != null ? Timestamp.fromDate(expiryDate!) : null,
    };
  }
}

