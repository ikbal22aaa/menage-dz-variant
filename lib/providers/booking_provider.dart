import 'package:flutter/foundation.dart';
import '../models/booking_model.dart';
import '../services/booking_service.dart';
import '../config/constants.dart';

class BookingProvider extends ChangeNotifier {
  final BookingService _bookingService = BookingService();

  List<BookingModel> _bookings = [];
  bool _isLoading = false;
  String? _error;
  BookingServiceType? _selectedServiceType;
  DateTime? _selectedDate;
  String? _selectedTimeSlot;
  double _surface = 0;
  double _price = 0;
  String? _selectedCity;

  List<BookingModel> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String? get error => _error;
  BookingServiceType? get selectedServiceType => _selectedServiceType;
  DateTime? get selectedDate => _selectedDate;
  String? get selectedTimeSlot => _selectedTimeSlot;
  double get surface => _surface;
  double get price => _price;
  String? get selectedCity => _selectedCity;

  double _calculatePriceForService(BookingServiceType serviceType, double surfaceArea) {
    String key;
    switch (serviceType) {
      case BookingServiceType.classique:
        key = AppConstants.serviceClassique;
        break;
      case BookingServiceType.grandNettoyage:
        key = AppConstants.serviceGrandNettoyage;
        break;
      case BookingServiceType.apresTravaux:
        key = AppConstants.serviceApresTravaux;
        break;
    }
    final basePrice = AppConstants.basePrices[key] ?? 150.0;
    return basePrice * surfaceArea;
  }

  void loadBookings([String? clientId]) {
    _isLoading = true;
    _error = null;
    notifyListeners();

    _bookingService.getBookingsStream(clientId ?? '').listen(
      (bookings) {
        _bookings = bookings;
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

  void loadAgentBookings(String teamId) {
    _isLoading = true;
    _error = null;
    notifyListeners();

    _bookingService.getAgentBookingsStream(teamId).listen(
      (bookings) {
        _bookings = bookings;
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

  Future<bool> createBooking(BookingModel booking) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _bookingService.createBooking(booking);
      _isLoading = false;
      _resetFilters();
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateBookingStatus(String bookingId, BookingStatus status) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _bookingService.updateBookingStatus(bookingId, status);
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

  Future<bool> updateStatus(String bookingId, BookingStatus status) async {
    return updateBookingStatus(bookingId, status);
  }

  Future<bool> cancelBooking(String bookingId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _bookingService.cancelBooking(bookingId);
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

  void calculatePrice(BookingServiceType serviceType, double surfaceArea) {
    _surface = surfaceArea;
    _price = _calculatePriceForService(serviceType, surfaceArea);
    notifyListeners();
  }

  void setServiceType(BookingServiceType? type) {
    _selectedServiceType = type;
    if (type != null && _surface > 0) {
      _price = _calculatePriceForService(type, _surface);
    }
    notifyListeners();
  }

  void setDate(DateTime? date) {
    _selectedDate = date;
    notifyListeners();
  }

  void setTimeSlot(String? timeSlot) {
    _selectedTimeSlot = timeSlot;
    notifyListeners();
  }

  void setSurface(double surface) {
    _surface = surface;
    if (_selectedServiceType != null) {
      _price = _calculatePriceForService(_selectedServiceType!, surface);
    }
    notifyListeners();
  }

  void setCity(String? city) {
    _selectedCity = city;
    notifyListeners();
  }

  void _resetFilters() {
    _selectedServiceType = null;
    _selectedDate = null;
    _selectedTimeSlot = null;
    _surface = 0;
    _price = 0;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
