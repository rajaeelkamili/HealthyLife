class Appointment {
  final int? id;
  final String doctorName;
  final String speciality;
  final String diseaseType;
  final DateTime date;
  final String? notes;
  final bool isCompleted;
  final bool reminderEnabled;
  final int reminderMinutesBefore;
  final int? userId;


  Appointment({
    this.id,
    required this.doctorName,
    this.speciality = '', // Valeur par défaut non-null
    this.diseaseType = '', // Valeur par défaut non-null
    required this.date,      // Pas de valeur par défaut ici, car elle est obligatoire
    this.notes,
    this.isCompleted = false,
    this.reminderEnabled = true,
    this.reminderMinutesBefore = 60,
    this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'doctorName': doctorName,
      'speciality': speciality,
      'diseaseType': diseaseType,
      'date': date.toIso8601String(),
      'notes': notes,
      'is_completed': isCompleted ? 1 : 0,
      'reminder_enabled': reminderEnabled ? 1 : 0,
      'reminder_minutes_before': reminderMinutesBefore,
      'user_id': userId,
    };
  }

  factory Appointment.fromMap(Map<String, dynamic> map) {
    return Appointment(
      id: map['id'] as int?,
      doctorName: (map['doctor_name'] as String?) ?? '',
      speciality: (map['speciality'] as String?) ?? '',
      diseaseType: (map['disease_type'] as String?) ?? '',
      date: DateTime.parse(map['date'] as String),
      notes: map['notes'] as String?,
      isCompleted: (map['is_completed'] ?? 0) == 1,
      reminderEnabled: (map['reminder_enabled'] ?? 1) == 1,
      reminderMinutesBefore: map['reminder_minutes_before'] ?? 60,
      userId: map['user_id'],
    );
  }

  // Méthode copyWith pour faciliter la modification
  Appointment copyWith({
    int? id,
    String? doctorName,
    String? speciality,
    String? diseaseType,
    DateTime? date,
    String? notes,
    bool? isCompleted,
    bool? reminderEnabled,
    int? reminderMinutesBefore,
    int? userId,
  }) {
    return Appointment(
      id: id ?? this.id,
      doctorName: doctorName ?? this.doctorName,
      speciality: speciality ?? this.speciality,
      diseaseType: diseaseType ?? this.diseaseType,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderMinutesBefore: reminderMinutesBefore ?? this.reminderMinutesBefore,
      userId: userId ?? this.userId,
    );
  }

  // Getters utiles
  bool get isPast => date.isBefore(DateTime.now());

  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool get isUpcoming => date.isAfter(DateTime.now());

  String get formattedDate {
    return '${date.day}/${date.month}/${date.year}';
  }

  String get formattedTime {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}