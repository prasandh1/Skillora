class PracticeSession {
  const PracticeSession({
    required this.id,
    required this.skillId,
    required this.skillName,
    required this.minutes,
    required this.timestamp,
    this.note = '',
  });

  final String id;
  final String skillId;
  final String skillName;
  final int minutes;
  final DateTime timestamp;
  final String note;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'skillId': skillId,
      'skillName': skillName,
      'minutes': minutes,
      'timestamp': timestamp.toIso8601String(),
      'note': note,
    };
  }

  factory PracticeSession.fromJson(Map<String, dynamic> json) {
    return PracticeSession(
      id: json['id'] as String? ?? '',
      skillId: json['skillId'] as String? ?? '',
      skillName: json['skillName'] as String? ?? '',
      minutes: (json['minutes'] as num?)?.toInt() ?? 0,
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
      note: json['note'] as String? ?? '',
    );
  }
}
