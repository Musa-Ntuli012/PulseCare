import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum MedicationFrequency {
  onceDaily,
  twiceDaily,
  threeTimesDaily,
  fourTimesDaily,
  everyOtherDay,
  weekly,
  asNeeded,
}

extension MedicationFrequencyExtension on MedicationFrequency {
  String get displayName {
    switch (this) {
      case MedicationFrequency.onceDaily:
        return 'Once daily';
      case MedicationFrequency.twiceDaily:
        return 'Twice daily';
      case MedicationFrequency.threeTimesDaily:
        return 'Three times daily';
      case MedicationFrequency.fourTimesDaily:
        return 'Four times daily';
      case MedicationFrequency.everyOtherDay:
        return 'Every other day';
      case MedicationFrequency.weekly:
        return 'Weekly';
      case MedicationFrequency.asNeeded:
        return 'As needed';
    }
  }
}

class MedicationModel {
  final String id;
  final String userId;
  final String name;
  final String dosage;
  final MedicationFrequency frequency;
  final List<TimeOfDay> reminderTimes;
  final String? notes;
  final String? prescriptionImageUrl;
  final bool isActive;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MedicationModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.reminderTimes,
    this.notes,
    this.prescriptionImageUrl,
    this.isActive = true,
    required this.startDate,
    this.endDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MedicationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MedicationModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      name: data['name'] ?? '',
      dosage: data['dosage'] ?? '',
      frequency: MedicationFrequency.values.firstWhere(
        (e) => e.name == data['frequency'],
        orElse: () => MedicationFrequency.onceDaily,
      ),
      reminderTimes: (data['reminderTimes'] as List<dynamic>?)
              ?.map((e) {
                final parts = (e as String).split(':');
                return TimeOfDay(
                  hour: int.parse(parts[0]),
                  minute: int.parse(parts[1]),
                );
              })
              .toList() ??
          [],
      notes: data['notes'],
      prescriptionImageUrl: data['prescriptionImageUrl'],
      isActive: data['isActive'] ?? true,
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: data['endDate'] != null
          ? (data['endDate'] as Timestamp).toDate()
          : null,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'name': name,
      'dosage': dosage,
      'frequency': frequency.name,
      'reminderTimes': reminderTimes
          .map((t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}')
          .toList(),
      'notes': notes,
      'prescriptionImageUrl': prescriptionImageUrl,
      'isActive': isActive,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    };
  }

  MedicationModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? dosage,
    MedicationFrequency? frequency,
    List<TimeOfDay>? reminderTimes,
    String? notes,
    String? prescriptionImageUrl,
    bool? isActive,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MedicationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      reminderTimes: reminderTimes ?? this.reminderTimes,
      notes: notes ?? this.notes,
      prescriptionImageUrl: prescriptionImageUrl ?? this.prescriptionImageUrl,
      isActive: isActive ?? this.isActive,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get nextReminderTime {
    if (reminderTimes.isEmpty) return 'No reminder set';
    
    final now = TimeOfDay.now();
    final upcoming = reminderTimes.where((t) {
      return t.hour > now.hour || (t.hour == now.hour && t.minute > now.minute);
    }).toList();
    
    if (upcoming.isNotEmpty) {
      final next = upcoming.first;
      return '${next.hour.toString().padLeft(2, '0')}:${next.minute.toString().padLeft(2, '0')}';
    }
    
    // Return first time of next day
    final next = reminderTimes.first;
    return 'Tomorrow ${next.hour.toString().padLeft(2, '0')}:${next.minute.toString().padLeft(2, '0')}';
  }
}

class MedicationLog {
  final String id;
  final String medicationId;
  final String userId;
  final DateTime scheduledTime;
  final DateTime? takenTime;
  final bool wasTaken;
  final bool wasSkipped;
  final String? notes;

  const MedicationLog({
    required this.id,
    required this.medicationId,
    required this.userId,
    required this.scheduledTime,
    this.takenTime,
    this.wasTaken = false,
    this.wasSkipped = false,
    this.notes,
  });

  factory MedicationLog.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MedicationLog(
      id: doc.id,
      medicationId: data['medicationId'] ?? '',
      userId: data['userId'] ?? '',
      scheduledTime: (data['scheduledTime'] as Timestamp).toDate(),
      takenTime: data['takenTime'] != null
          ? (data['takenTime'] as Timestamp).toDate()
          : null,
      wasTaken: data['wasTaken'] ?? false,
      wasSkipped: data['wasSkipped'] ?? false,
      notes: data['notes'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'medicationId': medicationId,
      'userId': userId,
      'scheduledTime': Timestamp.fromDate(scheduledTime),
      'takenTime': takenTime != null ? Timestamp.fromDate(takenTime!) : null,
      'wasTaken': wasTaken,
      'wasSkipped': wasSkipped,
      'notes': notes,
    };
  }
}

