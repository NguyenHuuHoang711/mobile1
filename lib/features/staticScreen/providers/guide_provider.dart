import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/index.dart';

class GuideProvider extends ChangeNotifier {
  final GuideService _guideService;

  List<Guide> _guides = [];
  Guide? _selectedGuide;
  bool _isLoading = false;
  String? _error;

  GuideProvider(this._guideService);

  // Getters
  List<Guide> get guides => _guides;
  Guide? get selectedGuide => _selectedGuide;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Fetch guides
  Future<void> fetchGuides({
    String? location,
    double? minRating,
    int page = 1,
    int limit = 10,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _guides = await _guideService.getGuides(
        location: location,
        minRating: minRating,
        page: page,
        limit: limit,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e, stacktrace) {
      print('🔴 LỖI FETCH GUIDES: $e');
      print('🔴 CHI TIẾT LỖI: $stacktrace');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch single guide
  Future<void> fetchGuide(String guideId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedGuide = await _guideService.getGuideById(guideId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Choose guide
  Future<bool> chooseGuide(String guideId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _guideService.chooseGuide(guideId);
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
