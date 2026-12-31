import 'package:cloud_firestore/cloud_firestore.dart';

enum RequestStatus {
  pending('Pending'),
  inProgress('In Progress'),
  completed('Completed');

  const RequestStatus(this.label);

  final String label;

  static RequestStatus fromString(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'in progress' || 'inprogress' || 'in_progress' => RequestStatus.inProgress,
      'completed' => RequestStatus.completed,
      _ => RequestStatus.pending,
    };
  }
}

class CommunityRequest {
  const CommunityRequest({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.authorId,
    required this.authorName,
    this.status = RequestStatus.pending,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String location;
  final String authorId;
  final String authorName;
  final RequestStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool isOwnedBy(String? uid) => uid != null && uid.isNotEmpty && authorId == uid;

  CommunityRequest copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? location,
    String? authorId,
    String? authorName,
    RequestStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CommunityRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title.trim(),
      'description': description.trim(),
      'category': category.trim(),
      'location': location.trim(),
      'authorId': authorId,
      'authorName': authorName.trim(),
      'status': status.label,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory CommunityRequest.fromMap(Map<String, dynamic> map, {String? docId}) {
    return CommunityRequest(
      id: map['id'] as String? ?? docId ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      category: map['category'] as String? ?? 'Other',
      location: map['location'] as String? ?? '',
      authorId: map['authorId'] as String? ?? '',
      authorName: map['authorName'] as String? ?? 'Community Member',
      status: RequestStatus.fromString(map['status'] as String?),
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
