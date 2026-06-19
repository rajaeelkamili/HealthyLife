class Habit {
  final int? id;
  final String name;
  final String? description;
  final String icon;
  final int targetValue;
  final int currentValue;
  final String unit;
  final DateTime date;
  final int userId;

  Habit({
    this.id,
    required this.name,
    this.description,
    this.icon = 'check_circle',
    this.targetValue = 1,
    this.currentValue = 0,
    this.unit = 'fois',
    required this.date,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'target_value': targetValue,
      'current_value': currentValue,
      'unit': unit,
      'date': date.toIso8601String(),
      'user_id': userId,
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      icon: map['icon'] ?? 'check_circle',
      targetValue: map['target_value'] ?? 1,
      currentValue: map['current_value'] ?? 0,
      unit: map['unit'] ?? 'fois',
      date: DateTime.parse(map['date']),
      userId: map['user_id'],
    );
  }

  // Méthode copyWith pour faciliter les modifications
  Habit copyWith({
    int? id,
    String? name,
    String? description,
    String? icon,
    int? targetValue,
    int? currentValue,
    String? unit,
    DateTime? date,
    int? userId,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      unit: unit ?? this.unit,
      date: date ?? this.date,
      userId: userId ?? this.userId,
    );
  }

  // Getters utiles
  double get progress {
    if (targetValue == 0) return 0;
    return (currentValue / targetValue).clamp(0.0, 1.0);
  }

  bool get isCompleted => currentValue >= targetValue;

  int get progressPercentage => (progress * 100).round();

  String get progressText => '$currentValue / $targetValue $unit';

  // Méthodes d'action
  Habit increment([int amount = 1]) {
    return copyWith(
      currentValue: (currentValue + amount).clamp(0, targetValue),
    );
  }

  Habit decrement([int amount = 1]) {
    return copyWith(
      currentValue: (currentValue - amount).clamp(0, targetValue),
    );
  }

  Habit reset() {
    return copyWith(currentValue: 0);
  }

  Habit complete() {
    return copyWith(currentValue: targetValue);
  }
}
