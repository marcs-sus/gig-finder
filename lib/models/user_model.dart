import 'package:cloud_firestore/cloud_firestore.dart';

/// A user profile (`users/{uid}`).
class UserModel {
  const UserModel({
    required this.uid,
    required this.displayName,
    required this.phone,
    required this.city,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromMap(String uid, Map<String, dynamic> data) {
    final rawCreatedAt = data['createdAt'];
    final rawUpdatedAt = data['updatedAt'];

    return UserModel(
      uid: uid,
      displayName: data['displayName'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      city: data['city'] as String? ?? '',
      createdAt: rawCreatedAt is Timestamp
          ? rawCreatedAt.toDate()
          : DateTime.now(),
      updatedAt: rawUpdatedAt is Timestamp
          ? rawUpdatedAt.toDate()
          : DateTime.now(),
    );
  }

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    return UserModel.fromMap(doc.id, doc.data() ?? const <String, dynamic>{});
  }

  final String uid;
  final String displayName;

  /// E.164 phone number (for example, "+5547999999999").
  final String phone;
  final String city;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Payload used when creating the profile document.
  Map<String, dynamic> toCreateMap() {
    return <String, dynamic>{
      'displayName': displayName.trim(),
      'phone': phone.trim(),
      'city': city.trim(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Payload used when editing the profile. `createdAt` is preserved.
  Map<String, dynamic> toUpdateMap() {
    return <String, dynamic>{
      'displayName': displayName.trim(),
      'phone': phone.trim(),
      'city': city.trim(),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  UserModel copyWith({
    String? uid,
    String? displayName,
    String? phone,
    String? city,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
