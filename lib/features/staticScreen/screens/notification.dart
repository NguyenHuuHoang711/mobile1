import 'package:flutter/material.dart' hide Notification;
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../providers/index.dart';
import '../models/index.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final provider = Provider.of<NotificationProvider>(
        context,
        listen: false,
      );
      provider.fetchNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: Consumer<NotificationProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.notifications.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.notifications_off,
                          size: 64,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No notifications',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: provider.notifications.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  itemBuilder: (context, index) {
                    return _buildNotificationItem(
                      provider.notifications[index],
                      () => _markAsRead(provider.notifications[index].id),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _markAsRead(String notificationId) async {
    final provider = Provider.of<NotificationProvider>(context, listen: false);
    await provider.markSingleAsRead(notificationId);
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _notificationMessage(Notification notification) {
    final payload = notification.payload;
    switch (notification.type) {
      case 'offer':
        return payload['offer_id'] != null
            ? 'You received a new offer for trip ${payload['trip_id'] ?? ''}.'
            : 'You received a new offer.';
      case 'accept':
        return payload['trip_id'] != null
            ? 'Your request for trip ${payload['trip_id']} was accepted.'
            : 'Your request was accepted.';
      case 'review':
        return 'Your trip is complete. Please leave a review.';
      default:
        return 'You have a new notification.';
    }
  }

  // Widget Header với hình nền
  Widget _buildHeader() {
    return SizedBox(
      height: 180, // Chiều cao header
      child: Stack(
        children: [
          // Hình nền (Cầu Rồng / Đà Nẵng)
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?auto=format&fit=crop&q=80&w=800', // Ảnh Đà Nẵng
              fit: BoxFit.cover,
            ),
          ),
          // Lớp phủ mờ nhẹ để chữ dễ đọc hơn (nếu cần)
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.1)),
          ),
          // Nội dung Header
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '9:41', // Giả lập status bar trong design
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: const [
                          Icon(
                            Icons.signal_cellular_alt,
                            color: Colors.white,
                            size: 18,
                          ),
                          SizedBox(width: 5),
                          Icon(Icons.wifi, color: Colors.white, size: 18),
                          SizedBox(width: 5),
                          Icon(
                            Icons.battery_full,
                            color: Colors.white,
                            size: 18,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Notifications',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.search, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget hiển thị từng item thông báo
  Widget _buildNotificationItem(
    Notification notification,
    VoidCallback onMarkAsRead,
  ) {
    final isRead = notification.isRead;
    final message = _notificationMessage(notification);
    final date = _formatDate(notification.createdAt);

    return Container(
      color: isRead ? Colors.white : Colors.blue.shade50,
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar + Badge Icon
          Stack(
            children: [
              Container(
                margin: const EdgeInsets.only(right: 5, bottom: 5),
                child: CircleAvatar(
                  radius: 25,
                  backgroundColor: primaryColor,
                  child: Icon(
                    _badgeIconData(notification.type),
                    color: Colors.white,
                  ),
                ),
              ),
              // Badge Icon nhỏ ở góc
              Positioned(
                right: 0,
                bottom: 0,
                child: _buildBadgeIcon(notification.type),
              ),
            ],
          ),
          const SizedBox(width: 15),
          // Nội dung Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF333333),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  date,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                if (!isRead)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: onMarkAsRead,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('Mark as read'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _badgeIconData(String type) {
    switch (type) {
      case 'accept':
        return Icons.location_on;
      case 'offer':
        return Icons.description;
      case 'review':
        return Icons.edit;
      default:
        return Icons.notifications;
    }
  }

  // Helper tạo Badge Icon (tròn nhỏ)
  Widget _buildBadgeIcon(String type) {
    IconData icon;
    Color color;

    switch (type) {
      case 'accept':
        icon = Icons.location_on;
        color = Colors.green; // Màu xanh lá mạ
        break;
      case 'offer':
        icon = Icons.description; // Icon tờ giấy
        color = Colors.amber; // Màu vàng
        break;
      case 'review':
        icon = Icons.edit;
        color = Colors.blue; // Màu xanh dương
        break;
      default:
        icon = Icons.notifications;
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2), // Viền trắng
      ),
      child: Icon(icon, size: 12, color: Colors.white),
    );
  }
}
