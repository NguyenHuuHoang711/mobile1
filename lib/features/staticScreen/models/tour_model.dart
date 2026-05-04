import 'user_model.dart';

class Tour {
  final String id;
  final String title;
  final String providerId;
  final String description;
  final String price;
  final String duration;
  final List<String> tags;
  final List<String> images;
  final bool featured;
  final DateTime createdAt;
  final DateTime updatedAt;
  final User provider;

  Tour({
    required this.id,
    required this.title,
    required this.providerId,
    required this.description,
    required this.price,
    required this.duration,
    required this.tags,
    required this.images,
    required this.featured,
    required this.createdAt,
    required this.updatedAt,
    required this.provider,
  });

  factory Tour.fromJson(Map<String, dynamic> json) {
    return Tour(
      id: json['id'] as String,
      title: json['title'] as String,
      providerId: json['provider_id'] as String,
      description: json['description'] as String? ?? '',
      price: json['price'] as String? ?? '0.00',
      duration: json['duration'] as String? ?? '',
      tags: List<String>.from(json['tags'] as List? ?? []),
      images: List<String>.from(json['images'] as List? ?? []),
      featured: json['featured'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      provider: User.fromJson(json['provider'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'provider_id': providerId,
      'description': description,
      'price': price,
      'duration': duration,
      'tags': tags,
      'images': images,
      'featured': featured,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'provider': provider.toJson(),
    };
  }
}
