import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review_model.dart';

class ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _reviewsRef => _firestore.collection('reviews');

  Future<String> createReview(ReviewModel review) async {
    final docRef = _reviewsRef.doc();
    final newReview = ReviewModel(
      id: docRef.id,
      bookingId: review.bookingId,
      clientId: review.clientId,
      clientName: review.clientName,
      clientPhotoUrl: review.clientPhotoUrl,
      teamId: review.teamId,
      teamName: review.teamName,
      rating: review.rating,
      comment: review.comment,
      createdAt: DateTime.now(),
    );
    await docRef.set(newReview.toMap());
    return docRef.id;
  }

  Stream<List<ReviewModel>> getReviewsByTeam(String teamId) {
    return _reviewsRef
        .where('teamId', isEqualTo: teamId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                ReviewModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  Stream<List<ReviewModel>> getReviewsByBooking(String bookingId) {
    return _reviewsRef
        .where('bookingId', isEqualTo: bookingId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                ReviewModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  Future<double> getAverageRating(String teamId) async {
    final snapshot = await _reviewsRef.where('teamId', isEqualTo: teamId).get();
    if (snapshot.docs.isEmpty) return 0.0;

    double total = 0;
    for (final doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      total += (data['rating'] ?? 0).toDouble();
    }
    return total / snapshot.docs.length;
  }

  Future<bool> canReview(String clientId, String bookingId) async {
    final existingReview = await _reviewsRef
        .where('clientId', isEqualTo: clientId)
        .where('bookingId', isEqualTo: bookingId)
        .limit(1)
        .get();
    return existingReview.docs.isEmpty;
  }

  Stream<List<ReviewModel>> getReviewsByClient(String clientId) {
    return _reviewsRef
        .where('clientId', isEqualTo: clientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                ReviewModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }
}
