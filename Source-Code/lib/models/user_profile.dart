import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    this.phone = '',
    this.location = '',
    this.bio = '',
    this.photoUrl = '',
    this.allowPhoneContact = true,
    this.allowEmailContact = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String location;
  final String bio;
  final String photoUrl;
  final bool allowPhoneContact;
  final bool allowEmailContact;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? location,
    String? bio,
    String? photoUrl,
    bool? allowPhoneContact,
    bool? allowEmailContact,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      bio: bio ?? this.bio,
      photoUrl: photoUrl ?? this.photoUrl,
      allowPhoneContact: allowPhoneContact ?? this.allowPhoneContact,
      allowEmailContact: allowEmailContact ?? this.allowEmailContact,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'location': location.trim(),
      'bio': bio.trim(),
      'photoUrl': photoUrl.trim(),
      'allowPhoneContact': allowPhoneContact,
      'allowEmailContact': allowEmailContact,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map, {String? docId}) {
    return UserProfile(
      uid: map['uid'] as String? ?? docId ?? '',
      fullName: map['fullName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      location: map['location'] as String? ?? '',
      bio: map['bio'] as String? ?? '',
      photoUrl: map['photoUrl'] as String? ?? '',
      allowPhoneContact: map['allowPhoneContact'] as bool? ?? true,
      allowEmailContact: map['allowEmailContact'] as bool? ?? true,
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
