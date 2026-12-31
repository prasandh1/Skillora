import 'package:cloud_firestore/cloud_firestore.dart';

class Skill {
  const Skill({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.providerId,
    required this.providerName,
    this.providerPhone = '',
    this.providerEmail = '',
    this.allowPhoneContact = true,
    this.allowEmailContact = true,
    required this.experienceYears,
    required this.availability,
    required this.location,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final String providerId;
  final String providerName;
  final String providerPhone;
  final String providerEmail;
  final bool allowPhoneContact;
  final bool allowEmailContact;
  final int experienceYears;
  final String availability;
  final String location;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get experienceLabel {
    if (experienceYears <= 0) return 'Beginner';
    if (experienceYears == 1) return '1 year exp.';
    return '$experienceYears years exp.';
  }

  bool isOwnedBy(String? uid) => uid != null && uid.isNotEmpty && providerId == uid;

  Skill copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    String? providerId,
    String? providerName,
    String? providerPhone,
    String? providerEmail,
    bool? allowPhoneContact,
    bool? allowEmailContact,
    int? experienceYears,
    String? availability,
    String? location,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Skill(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      providerId: providerId ?? this.providerId,
      providerName: providerName ?? this.providerName,
      providerPhone: providerPhone ?? this.providerPhone,
      providerEmail: providerEmail ?? this.providerEmail,
      allowPhoneContact: allowPhoneContact ?? this.allowPhoneContact,
      allowEmailContact: allowEmailContact ?? this.allowEmailContact,
      experienceYears: experienceYears ?? this.experienceYears,
      availability: availability ?? this.availability,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name.trim(),
      'category': category.trim(),
      'description': description.trim(),
      'providerId': providerId,
      'providerName': providerName.trim(),
      'providerPhone': providerPhone.trim(),
      'providerEmail': providerEmail.trim(),
      'allowPhoneContact': allowPhoneContact,
      'allowEmailContact': allowEmailContact,
      'experienceYears': experienceYears,
      'availability': availability.trim(),
      'location': location.trim(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory Skill.fromMap(Map<String, dynamic> map, {String? docId}) {
    return Skill(
      id: map['id'] as String? ?? docId ?? '',
      name: map['name'] as String? ?? '',
      category: map['category'] as String? ?? 'Other',
      description: map['description'] as String? ?? '',
      providerId: map['providerId'] as String? ?? '',
      providerName: map['providerName'] as String? ?? 'Community Member',
      providerPhone: map['providerPhone'] as String? ?? '',
      providerEmail: map['providerEmail'] as String? ?? '',
      allowPhoneContact: map['allowPhoneContact'] as bool? ?? true,
      allowEmailContact: map['allowEmailContact'] as bool? ?? true,
      experienceYears: (map['experienceYears'] as num?)?.toInt() ?? 0,
      availability: map['availability'] as String? ?? 'Flexible',
      location: map['location'] as String? ?? '',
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
