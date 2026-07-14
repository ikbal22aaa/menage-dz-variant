import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _bookingsRef => _firestore.collection('bookings');

  Future<String> createBooking(BookingModel booking) async {
    final docRef = _bookingsRef.doc();
    final newBooking = booking.copyWith(id: docRef.id);
    await docRef.set(newBooking.toMap());
    return docRef.id;
  }

  Stream<List<BookingModel>> getBookingsStream(String clientId) {
    return _bookingsRef
        .where('clientId', isEqualTo: clientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                BookingModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  Stream<List<BookingModel>> getAgentBookingsStream(String teamId) {
    return _bookingsRef
        .where('teamId', isEqualTo: teamId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                BookingModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  Future<BookingModel?> getBookingById(String bookingId) async {
    final doc = await _bookingsRef.doc(bookingId).get();
    if (doc.exists && doc.data() != null) {
      return BookingModel.fromMap(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  Future<void> updateBookingStatus(
      String bookingId, BookingStatus status) async {
    await _bookingsRef.doc(bookingId).update({
      'status': status.name,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> updatePaymentStatus(
      String bookingId, String paymentStatus) async {
    await _bookingsRef.doc(bookingId).update({
      'paymentStatus': paymentStatus,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> cancelBooking(String bookingId) async {
    await _bookingsRef.doc(bookingId).update({
      'status': BookingStatus.cancelled.name,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Stream<List<BookingModel>> getAvailableBookings(String city) {
    return _bookingsRef
        .where('city', isEqualTo: city)
        .where('status', isEqualTo: BookingStatus.pending.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                BookingModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  Future<void> assignTeamToBooking(
      String bookingId, String teamId, String teamName) async {
    await _bookingsRef.doc(bookingId).update({
      'teamId': teamId,
      'teamName': teamName,
      'status': BookingStatus.accepted.name,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }
}
