class Skill {
  const Skill({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.completedMinutes,
    required this.targetMinutes,
    required this.sessionsCount,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final int completedMinutes;
  final int targetMinutes;
  final int sessionsCount;
  final DateTime createdAt;

  double get progress {
    if (targetMinutes <= 0) return 0;
    return (completedMinutes / targetMinutes).clamp(0.0, 1.0);
  }

  int get progressPercent => (progress * 100).round();

  bool get isCompleted => completedMinutes >= targetMinutes && targetMinutes > 0;

  Skill copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    int? completedMinutes,
    int? targetMinutes,
    int? sessionsCount,
    DateTime? createdAt,
  }) {
    return Skill(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      completedMinutes: completedMinutes ?? this.completedMinutes,
      targetMinutes: targetMinutes ?? this.targetMinutes,
      sessionsCount: sessionsCount ?? this.sessionsCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'completedMinutes': completedMinutes,
      'targetMinutes': targetMinutes,
      'sessionsCount': sessionsCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Skill.fromJson(Map<String, dynamic> json) {
    return Skill(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? 'Coding',
      description: json['description'] as String? ?? '',
      completedMinutes: (json['completedMinutes'] as num?)?.toInt() ?? 0,
      targetMinutes: (json['targetMinutes'] as num?)?.toInt() ?? 60,
      sessionsCount: (json['sessionsCount'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
