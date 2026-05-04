import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/index.dart';

class TourProvider extends ChangeNotifier {
  final TourService _tourService;

  List<Tour> _tours = [];
  Tour? _selectedTour;
  bool _isLoading = false;
  String? _error;

  TourProvider(this._tourService);

  // Getters
  List<Tour> get tours => _tours;
  Tour? get selectedTour => _selectedTour;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Fetch tours
  Future<void> fetchTours({
    bool? featured,
    String? q,
    int page = 1,
    int limit = 10,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tours = await _tourService.getTours(
        featured: featured,
        q: q,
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

  // Fetch single tour
  Future<void> fetchTour(String tourId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedTour = await _tourService.getTourById(tourId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Book tour
  Future<bool> bookTour(String tourId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _tourService.bookTour(tourId);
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
