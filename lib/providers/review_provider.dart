import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/review_model.dart';
import '../services/review_service.dart';

class ReviewProvider extends ChangeNotifier {
  final ReviewService _reviewService = ReviewService();

  List<ReviewModel> _reviews = [];
  bool _isLoading = false;
  String? _error;
  double _averageRating = 0;
  bool _canReview = false;
  StreamSubscription<List<ReviewModel>>? _reviewsSubscription;

  List<ReviewModel> get reviews => _reviews;
  bool get isLoading => _isLoading;
  String? get error => _error;
  double get averageRating => _averageRating;
  bool get canReview => _canReview;

  void loadReviewsForTeam(String teamId) {
    _isLoading = true;
    _error = null;
    notifyListeners();

    _reviewsSubscription?.cancel();
    _reviewsSubscription = _reviewService.getReviewsByTeam(teamId).listen(
      (reviews) {
        _reviews = reviews;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void loadReviewsForBooking(String bookingId) {
    _isLoading = true;
    _error = null;
    notifyListeners();

    _reviewsSubscription?.cancel();
    _reviewsSubscription = _reviewService.getReviewsByBooking(bookingId).listen(
      (reviews) {
        _reviews = reviews;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<bool> addReview({
    required String bookingId,
    required String clientId,
    required String clientName,
    String clientPhotoUrl = '',
    required String teamId,
    required String teamName,
    required int rating,
    String comment = '',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final review = ReviewModel(
        id: '',
        bookingId: bookingId,
        clientId: clientId,
        clientName: clientName,
        clientPhotoUrl: clientPhotoUrl,
        teamId: teamId,
        teamName: teamName,
        rating: rating,
        comment: comment,
      );

      await _reviewService.createReview(review);

      _canReview = false;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> checkCanReview(String clientId, String bookingId) async {
    try {
      _canReview = await _reviewService.canReview(clientId, bookingId);
      notifyListeners();
    } catch (e) {
      _canReview = false;
      notifyListeners();
    }
  }

  Future<void> loadAverageRating(String teamId) async {
    try {
      _averageRating = await _reviewService.getAverageRating(teamId);
      notifyListeners();
    } catch (e) {
      _averageRating = 0;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _reviewsSubscription?.cancel();
    super.dispose();
  }
}
