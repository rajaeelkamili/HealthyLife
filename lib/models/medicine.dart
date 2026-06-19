class Medicine {
  final int? id;
  final String name;
  final String dosage;
  final String frequency;
  final List<String> timeSlots;
  final DateTime startDate;
  final DateTime? endDate;
  final String? notes;
  final bool isActive;
  final int userId;

  Medicine({
    this.id,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.timeSlots,
    required this.startDate,
    this.endDate,
    this.notes,
    this.isActive = true,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'time_slots': timeSlots.join(','),
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'notes': notes,
      'is_active': isActive ? 1 : 0,
      'user_id': userId,
    };
  }

  factory Medicine.fromMap(Map<String, dynamic> map) {
    return Medicine(
      id: map['id'],
      name: map['name'],
      dosage: map['dosage'],
      frequency: map['frequency'],
      timeSlots: (map['time_slots'] as String).split(','),
      startDate: DateTime.parse(map['start_date']),
      endDate: map['end_date'] != null ? DateTime.parse(map['end_date']) : null,
      notes: map['notes'],
      isActive: (map['is_active'] ?? 1) == 1,
      userId: map['user_id'],
    );
  }

  // Méthode copyWith
  Medicine copyWith({
    int? id,
    String? name,
    String? dosage,
    String? frequency,
    List<String>? timeSlots,
    DateTime? startDate,
    DateTime? endDate,
    String? notes,
    bool? isActive,
    int? userId,
  }) {
    return Medicine(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      timeSlots: timeSlots ?? this.timeSlots,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      userId: userId ?? this.userId,
    );
  }

  // Getters utiles
  bool shouldTakeToday() {
    final now = DateTime.now();
    if (now.isBefore(startDate)) return false;
    if (endDate != null && now.isAfter(endDate!)) return false;

    switch (frequency.toLowerCase()) {
      case 'quotidien':
      case 'daily':
        return true;
      case 'hebdomadaire':
      case 'weekly':
        return now.weekday == startDate.weekday;
      case 'au besoin':
      case 'as needed':
        return true;
      default:
        return true;
    }
  }

  DateTime? getNextDoseToday() {
    if (!shouldTakeToday()) return null;

    final now = DateTime.now();
    for (final timeSlot in timeSlots) {
      final parts = timeSlot.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);

      final doseTime = DateTime(now.year, now.month, now.day, hour, minute);
      if (doseTime.isAfter(now)) {
        return doseTime;
      }
    }
    return null;
  }

  List<DateTime> getTodayDoses() {
    if (!shouldTakeToday()) return [];

    final now = DateTime.now();
    return timeSlots.map((timeSlot) {
      final parts = timeSlot.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      return DateTime(now.year, now.month, now.day, hour, minute);
    }).toList();
  }

  bool get hasEndDate => endDate != null;

  bool get isExpired => endDate != null && DateTime.now().isAfter(endDate!);

  String get frequencyDisplay {
    switch (frequency.toLowerCase()) {
      case 'quotidien':
      case 'daily':
        return '${timeSlots.length}x par jour';
      case 'hebdomadaire':
      case 'weekly':
        return '1x par semaine';
      default:
        return frequency;
    }
  }

  String get timeSlotsDisplay => timeSlots.join(' • ');
}