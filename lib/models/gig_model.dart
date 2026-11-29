import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/tags.dart';

class _Unset {
  const _Unset();
}

const _unset = _Unset();

String? _nonEmptyString(Object? value) {
  if (value is! String) {
    return null;
  }
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

Object _deleteWhenEmpty(String? value) {
  final trimmed = value?.trim() ?? '';
  return trimmed.isEmpty ? FieldValue.delete() : trimmed;
}

/// A gig published by a contractor (`gigs/{gigId}`).
class GigModel {
  static const String statusActive = 'active';
  static const String statusClosed = 'closed';
  static const Set<String> validStatuses = <String>{statusActive, statusClosed};

  const GigModel({
    required this.id,
    required this.ownerId,
    this.ownerName,
    required this.title,
    required this.category,
    required this.description,
    this.neighborhood,
    this.priceRange,
    this.photoUrl,
    required this.city,
    this.location,
    this.status = statusActive,
    required this.createdAt,
  });

  /// Builds a gig from a Firestore document.
  factory GigModel.fromMap(String id, Map<String, dynamic> data) {
    final rawStatus = data['status'] as String? ?? statusActive;
    final rawCreatedAt = data['createdAt'];
    final rawLocation = data['location'];

    return GigModel(
      id: id,
      ownerId: data['ownerId'] as String? ?? '',
      ownerName: _nonEmptyString(data['ownerName']),
      title: data['title'] as String? ?? '',
      category: data['category'] as String? ?? '',
      description: data['description'] as String? ?? '',
      neighborhood: _nonEmptyString(data['neighborhood']),
      priceRange: _nonEmptyString(data['priceRange']),
      photoUrl: _nonEmptyString(data['photoUrl']),
      city: data['city'] as String? ?? '',
      location: rawLocation is GeoPoint ? rawLocation : null,
      status: validStatuses.contains(rawStatus) ? rawStatus : statusActive,
      createdAt: rawCreatedAt is Timestamp
          ? rawCreatedAt.toDate()
          : DateTime.now(),
    );
  }

  factory GigModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    return GigModel.fromMap(doc.id, doc.data() ?? const <String, dynamic>{});
  }

  final String id;
  final String ownerId;
  final String? ownerName;
  final String title;

  /// User-created tags stored comma-separated (for example, "reforma,montagem").
  final String category;
  final String description;
  final String? neighborhood;
  final String? priceRange;
  final String? photoUrl;
  final String city;
  final GeoPoint? location;
  final String status; // 'active' | 'closed'
  final DateTime createdAt;

  List<String> get tags => parseTags(category);

  bool get isActive => status == statusActive;

  /// Payload used when creating a gig. The document id is not persisted.
  Map<String, dynamic> toCreateMap() {
    final data = <String, dynamic>{
      'ownerId': ownerId,
      'title': title.trim(),
      'category': parseTags(category).join(','),
      'description': description.trim(),
      'city': city.trim(),
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };

    final name = _nonEmptyString(ownerName);
    if (name != null) {
      data['ownerName'] = name;
    }

    final cleanNeighborhood = _nonEmptyString(neighborhood);
    if (cleanNeighborhood != null) {
      data['neighborhood'] = cleanNeighborhood;
    }

    final cleanPriceRange = _nonEmptyString(priceRange);
    if (cleanPriceRange != null) {
      data['priceRange'] = cleanPriceRange;
    }

    final cleanPhotoUrl = _nonEmptyString(photoUrl);
    if (cleanPhotoUrl != null) {
      data['photoUrl'] = cleanPhotoUrl;
    }

    if (location != null) {
      data['location'] = location;
    }

    return data;
  }

  /// Payload used when editing a gig.
  ///
  /// Lifecycle fields (`ownerId`, `ownerName`, `city`, `status`, `createdAt`)
  /// and deferred fields (`photoUrl`, `location`) are intentionally preserved.
  Map<String, dynamic> toUpdateMap() {
    return <String, dynamic>{
      'title': title.trim(),
      'category': parseTags(category).join(','),
      'description': description.trim(),
      'neighborhood': _deleteWhenEmpty(neighborhood),
      'priceRange': _deleteWhenEmpty(priceRange),
      'location': location ?? FieldValue.delete(),
    };
  }

  /// Returns a copy with the provided fields replaced.
  ///
  /// Omit an optional field to keep its current value; pass `null` to clear it.
  GigModel copyWith({
    String? id,
    String? ownerId,
    Object? ownerName = _unset,
    String? title,
    String? category,
    String? description,
    Object? neighborhood = _unset,
    Object? priceRange = _unset,
    Object? photoUrl = _unset,
    String? city,
    Object? location = _unset,
    String? status,
    DateTime? createdAt,
  }) {
    return GigModel(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      ownerName: identical(ownerName, _unset)
          ? this.ownerName
          : ownerName as String?,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      neighborhood: identical(neighborhood, _unset)
          ? this.neighborhood
          : neighborhood as String?,
      priceRange: identical(priceRange, _unset)
          ? this.priceRange
          : priceRange as String?,
      photoUrl: identical(photoUrl, _unset)
          ? this.photoUrl
          : photoUrl as String?,
      city: city ?? this.city,
      location: identical(location, _unset)
          ? this.location
          : location as GeoPoint?,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
