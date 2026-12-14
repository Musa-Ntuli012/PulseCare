import 'package:cloud_firestore/cloud_firestore.dart';

enum AppointmentStatus { upcoming, completed, cancelled, missed }

class AppointmentModel {
  final String id;
  final String userId;
  final String doctorName;
  final String? specialty;
  final String? clinicName;
  final String? address;
  final String? phoneNumber;
  final DateTime dateTime;
  final int durationMinutes;
  final String? notes;
  final List<String> documentUrls;
  final AppointmentStatus status;
  final bool reminder24h;
  final bool reminder1h;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AppointmentModel({
    required this.id,
    required this.userId,
    required this.doctorName,
    this.specialty,
    this.clinicName,
    this.address,
    this.phoneNumber,
    required this.dateTime,
    this.durationMinutes = 30,
    this.notes,
    this.documentUrls = const [],
    this.status = AppointmentStatus.upcoming,
    this.reminder24h = true,
    this.reminder1h = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AppointmentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppointmentModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      doctorName: data['doctorName'] ?? '',
      specialty: data['specialty'],
      clinicName: data['clinicName'],
      address: data['address'],
      phoneNumber: data['phoneNumber'],
      dateTime: (data['dateTime'] as Timestamp).toDate(),
      durationMinutes: data['durationMinutes'] ?? 30,
      notes: data['notes'],
      documentUrls: (data['documentUrls'] as List<dynamic>?)?.cast<String>() ?? [],
      status: AppointmentStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => AppointmentStatus.upcoming,
      ),
      reminder24h: data['reminder24h'] ?? true,
      reminder1h: data['reminder1h'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'doctorName': doctorName,
      'specialty': specialty,
      'clinicName': clinicName,
      'address': address,
      'phoneNumber': phoneNumber,
      'dateTime': Timestamp.fromDate(dateTime),
      'durationMinutes': durationMinutes,
      'notes': notes,
      'documentUrls': documentUrls,
      'status': status.name,
      'reminder24h': reminder24h,
      'reminder1h': reminder1h,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    };
  }

  AppointmentModel copyWith({
    String? id,
    String? userId,
    String? doctorName,
    String? specialty,
    String? clinicName,
    String? address,
    String? phoneNumber,
    DateTime? dateTime,
    int? durationMinutes,
    String? notes,
    List<String>? documentUrls,
    AppointmentStatus? status,
    bool? reminder24h,
    bool? reminder1h,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      doctorName: doctorName ?? this.doctorName,
      specialty: specialty ?? this.specialty,
      clinicName: clinicName ?? this.clinicName,
      address: address ?? this.address,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      dateTime: dateTime ?? this.dateTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      notes: notes ?? this.notes,
      documentUrls: documentUrls ?? this.documentUrls,
      status: status ?? this.status,
      reminder24h: reminder24h ?? this.reminder24h,
      reminder1h: reminder1h ?? this.reminder1h,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isUpcoming => dateTime.isAfter(DateTime.now());
  bool get isPast => dateTime.isBefore(DateTime.now());
  
  DateTime get endTime => dateTime.add(Duration(minutes: durationMinutes));
  
  String get formattedDate {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }
  
  String get formattedTime {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}

