import 'user_model.dart';

class Conversation {
  final String id;
  final String type;
  final String? title;
  final DateTime createdAt;
  final List<User> users;

  Conversation({
    required this.id,
    required this.type,
    this.title,
    required this.createdAt,
    required this.users,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as String,
      type: json['type'] as String? ?? 'direct',
      title: json['title'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      users:
          (json['Users'] as List?)
              ?.map((u) => User.fromJson(u as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'created_at': createdAt.toIso8601String(),
      'Users': users.map((u) => u.toJson()).toList(),
    };
  }
}
