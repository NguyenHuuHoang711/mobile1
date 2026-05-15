import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/index.dart';

class TripProvider extends ChangeNotifier {
  final TripService _tripService;

  List<Trip> _trips = [];
  Trip? _selectedTrip;
  bool _isLoading = false;
  String? _error;

  TripProvider(this._tripService);

  // Getters
  List<Trip> get trips => _trips;
  Trip? get selectedTrip => _selectedTrip;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Create trip
  Future<bool> createTrip({
    required String title,
    required String location,
    required String date,
    required String startTime,
    required String endTime,
    required int travelerCount,
    required double fee,
    required String language,
    required List<String> attractions,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newTrip = await _tripService.createTrip(
        title: title,
        location: location,
        date: date,
        startTime: startTime,
        endTime: endTime,
        travelerCount: travelerCount,
        fee: fee,
        language: language,
        attractions: attractions,
      );

      _trips.add(newTrip);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e, stacktrace) {
      print('🔴 [TripService] Lỗi Parse JSON hoặc logic: $e');
      print('Chi tiết: $stacktrace');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Fetch trips
  Future<void> fetchTrips({
    String? ownerId,
    String? status,
    int page = 1,
    int limit = 10,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _trips = await _tripService.getTrips(
        ownerId: ownerId,
        status: status,
        page: page,
        limit: limit,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch single trip
  Future<void> fetchTrip(String tripId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedTrip = await _tripService.getTripById(tripId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update trip
  Future<bool> updateTrip({
    required String tripId,
    String? title,
    int? travelerCount,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedTrip = await _tripService.updateTrip(
        tripId: tripId,
        title: title,
        travelerCount: travelerCount,
      );

      final index = _trips.indexWhere((t) => t.id == tripId);
      if (index != -1) {
        _trips[index] = updatedTrip;
      }
      if (_selectedTrip?.id == tripId) {
        _selectedTrip = updatedTrip;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Mark trip as finished
  Future<bool> markTripFinished(String tripId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final finishedTrip = await _tripService.markTripFinished(tripId);

      final index = _trips.indexWhere((t) => t.id == tripId);
      if (index != -1) {
        _trips[index] = finishedTrip;
      }
      if (_selectedTrip?.id == tripId) {
        _selectedTrip = finishedTrip;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
