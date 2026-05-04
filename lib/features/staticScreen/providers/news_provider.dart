import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/index.dart';

class NewsProvider extends ChangeNotifier {
  final NewsService _newsService;

  List<News> _news = [];
  News? _selectedNews;
  bool _isLoading = false;
  String? _error;

  NewsProvider(this._newsService);

  // Getters
  List<News> get news => _news;
  News? get selectedNews => _selectedNews;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Fetch news
  Future<void> fetchNews({int page = 1, int limit = 10, String? tag}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _news = await _newsService.getNews(page: page, limit: limit, tag: tag);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch single news
  Future<void> fetchNewsById(String newsId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedNews = await _newsService.getNewsById(newsId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
