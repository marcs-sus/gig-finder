import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/gig_model.dart';

/// Firestore access for the `gigs` collection.
class GigRepository {
  GigRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _gigsRef =>
      _db.collection('gigs');

  /// Creates a gig and returns its document id.
  Future<String> createGig(GigModel gig) async {
    final doc = _gigsRef.doc();
    await doc.set(gig.copyWith(id: doc.id).toCreateMap());
    return doc.id;
  }

  /// Stream of the authenticated user's gigs, most recent first.
  Stream<List<GigModel>> streamMyGigs(String ownerId) {
    return _gigsRef
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => GigModel.fromFirestore(doc))
              .toList(growable: false),
        );
  }

  /// Stream of active gigs in [city], most recent first.
  Stream<List<GigModel>> streamActiveGigsByCity(String city) {
    return _gigsRef
        .where('city', isEqualTo: city)
        .where('status', isEqualTo: GigModel.statusActive)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => GigModel.fromFirestore(doc))
              .toList(growable: false),
        );
  }

  /// Updates the content of a gig. Lifecycle fields are preserved.
  Future<void> updateGig(GigModel gig) async {
    await _gigsRef.doc(gig.id).update(gig.toUpdateMap());
  }

  Future<void> closeGig(String gigId) async {
    await _gigsRef.doc(gigId).update(<String, dynamic>{
      'status': GigModel.statusClosed,
    });
  }

  Future<void> reopenGig(String gigId) async {
    await _gigsRef.doc(gigId).update(<String, dynamic>{
      'status': GigModel.statusActive,
    });
  }

  Future<void> deleteGig(String gigId) async {
    await _gigsRef.doc(gigId).delete();
  }
}
