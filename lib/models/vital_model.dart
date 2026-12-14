import 'package:cloud_firestore/cloud_firestore.dart';

enum PulseStrength { weak, normal, strong }

class VitalModel {
  final String id;
  final String userId;
  final int? heartRate; // BPM
  final int? systolic; // mmHg
  final int? diastolic; // mmHg
  final PulseStrength? pulseStrength;
  final int? fatigueLevel; // 0-10
  final String? notes;
  final DateTime recordedAt;
  final DateTime createdAt;

  const VitalModel({
    required this.id,
    required this.userId,
    this.heartRate,
    this.systolic,
    this.diastolic,
    this.pulseStrength,
    this.fatigueLevel,
    this.notes,
    required this.recordedAt,
    required this.createdAt,
  });

  factory VitalModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return VitalModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      heartRate: data['heartRate'],
      systolic: data['systolic'],
      diastolic: data['diastolic'],
      pulseStrength: data['pulseStrength'] != null
          ? PulseStrength.values.firstWhere(
              (e) => e.name == data['pulseStrength'],
              orElse: () => PulseStrength.normal,
            )
          : null,
      fatigueLevel: data['fatigueLevel'],
      notes: data['notes'],
      recordedAt: (data['recordedAt'] as Timestamp).toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'heartRate': heartRate,
      'systolic': systolic,
      'diastolic': diastolic,
      'pulseStrength': pulseStrength?.name,
      'fatigueLevel': fatigueLevel,
      'notes': notes,
      'recordedAt': Timestamp.fromDate(recordedAt),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  VitalModel copyWith({
    String? id,
    String? userId,
    int? heartRate,
    int? systolic,
    int? diastolic,
    PulseStrength? pulseStrength,
    int? fatigueLevel,
    String? notes,
    DateTime? recordedAt,
    DateTime? createdAt,
  }) {
    return VitalModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      heartRate: heartRate ?? this.heartRate,
      systolic: systolic ?? this.systolic,
      diastolic: diastolic ?? this.diastolic,
      pulseStrength: pulseStrength ?? this.pulseStrength,
      fatigueLevel: fatigueLevel ?? this.fatigueLevel,
      notes: notes ?? this.notes,
      recordedAt: recordedAt ?? this.recordedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Health status indicators
  HeartRateStatus get heartRateStatus {
    if (heartRate == null) return HeartRateStatus.unknown;
    if (heartRate! < 60) return HeartRateStatus.low;
    if (heartRate! > 100) return HeartRateStatus.high;
    return HeartRateStatus.normal;
  }

  BloodPressureStatus get bloodPressureStatus {
    if (systolic == null || diastolic == null) return BloodPressureStatus.unknown;
    if (systolic! < 90 || diastolic! < 60) return BloodPressureStatus.low;
    if (systolic! >= 140 || diastolic! >= 90) return BloodPressureStatus.high;
    if (systolic! >= 120 || diastolic! >= 80) return BloodPressureStatus.elevated;
    return BloodPressureStatus.normal;
  }

  String get bloodPressureDisplay {
    if (systolic == null || diastolic == null) return '--/--';
    return '$systolic/$diastolic';
  }

  String get fatigueEmoji {
    if (fatigueLevel == null) return '😐';
    if (fatigueLevel! <= 2) return '😊';
    if (fatigueLevel! <= 4) return '🙂';
    if (fatigueLevel! <= 6) return '😐';
    if (fatigueLevel! <= 8) return '😔';
    return '😫';
  }
}

enum HeartRateStatus { low, normal, high, unknown }

enum BloodPressureStatus { low, normal, elevated, high, unknown }

