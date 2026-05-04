import 'user_model.dart';

class News {
  final String id;
  final String title;
  final String body;
  final String excerpt;
  final String authorId;
  final DateTime datePublished;
  final List<String> tags;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final User author;

  News({
    required this.id,
    required this.title,
    required this.body,
    required this.excerpt,
    required this.authorId,
    required this.datePublished,
    required this.tags,
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
    required this.author,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String? ?? '',
      excerpt: json['excerpt'] as String? ?? '',
      authorId: json['author_id'] as String,
      datePublished: DateTime.parse(json['date_published'] as String),
      tags: List<String>.from(json['tags'] as List? ?? []),
      imageUrl: json['image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      author: User.fromJson(json['author'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'excerpt': excerpt,
      'author_id': authorId,
      'date_published': datePublished.toIso8601String(),
      'tags': tags,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'author': author.toJson(),
    };
  }
}
