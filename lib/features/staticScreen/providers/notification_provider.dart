import 'package:flutter/material.dart' hide Notification;
import '../models/index.dart';
import '../services/index.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _notificationService;

  List<Notification> _notifications = [];
  bool _isLoading = false;
  String? _error;

  NotificationProvider(this._notificationService);

  // Getters
  List<Notification> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // Fetch notifications
  Future<void> fetchNotifications({
    bool? isRead,
    int page = 1,
    int limit = 10,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _notifications = await _notificationService.getNotifications(
        isRead: isRead,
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

  // Mark notifications as read
  Future<bool> markAsRead(List<String> notificationIds) async {
    try {
      await _notificationService.markAsRead(notificationIds);

      // Update local state
      for (var id in notificationIds) {
        final index = _notifications.indexWhere((n) => n.id == id);
        if (index != -1) {
          _notifications[index] = Notification(
            id: _notifications[index].id,
            userId: _notifications[index].userId,
            actorId: _notifications[index].actorId,
            type: _notifications[index].type,
            payload: _notifications[index].payload,
            isRead: true,
            createdAt: _notifications[index].createdAt,
          );
        }
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Mark single notification as read
  Future<bool> markSingleAsRead(String notificationId) async {
    return markAsRead([notificationId]);
  }
}
