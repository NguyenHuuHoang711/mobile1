import 'user_model.dart';

class Guide {
  final String userId;
  final List<String> languages;
  final Map<String, dynamic> pricingRules;
  final double ratingAvg;
  final int reviewCount;
  final String? videoUrl;
  final String? description;
  final double pricePerHour;
  final String location;
  final User user;

  Guide({
    required this.userId,
    required this.languages,
    required this.pricingRules,
    required this.ratingAvg,
    required this.reviewCount,
    this.videoUrl,
    this.description,
    this.pricePerHour = 0.0,
    required this.location,
    required this.user,
  });

  factory Guide.fromJson(Map<String, dynamic> json) {
    return Guide(
      userId: json['user_id'] as String,
      languages: List<String>.from(json['languages'] as List? ?? []),
      pricingRules: () {
        final pr = json['pricing_rules'];
        if (pr is Map<String, dynamic>) return pr;
        if (pr is Map) return Map<String, dynamic>.from(pr);
        return <String, dynamic>{};
      }(),
      ratingAvg: double.tryParse(json['rating_avg']?.toString() ?? '0') ?? 0.0,
      reviewCount: json['review_count'] as int? ?? 0,
      videoUrl: json['video_url'] as String?,
      description: json['description'] as String?,
      pricePerHour: (json['price_per_hour'] as num?)?.toDouble() ?? 0.0,
      location: json['location'] as String? ?? '',
      user: User.fromJson(json['User'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'languages': languages,
      'pricing_rules': pricingRules,
      'rating_avg': ratingAvg,
      'review_count': reviewCount,
      'video_url': videoUrl,
      'description': description,
      'price_per_hour': pricePerHour,
      'location': location,
      'User': user.toJson(),
    };
  }
}
