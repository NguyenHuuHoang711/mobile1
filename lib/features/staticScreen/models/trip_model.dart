import 'user_model.dart';

class Trip {
  final String id;
  final String ownerId;
  final String? guideId;
  final String title;
  final String location;
  final String date;
  final String startTime;
  final String endTime;
  final int travelerCount;
  final String fee;
  final String language;
  final List<String> attractions;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final User? owner;
  final User? guide;

  Trip({
    required this.id,
    required this.ownerId,
    this.guideId,
    required this.title,
    required this.location,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.travelerCount,
    required this.fee,
    required this.language,
    required this.attractions,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.owner,
    this.guide,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      guideId: json['guide_id'] as String?,
      title: json['title'] as String,
      location: json['location'] as String,
      date: json['date'] as String,
      startTime: json['start_time'] as String? ?? '',
      endTime: json['end_time'] as String? ?? '',
      travelerCount: json['traveler_count'] as int? ?? 1,
      fee: json['fee'] as String? ?? '0.00',
      language: json['language'] as String? ?? 'English',
      attractions: List<String>.from(json['attractions'] as List? ?? []),
      status: json['status'] as String? ?? 'open',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      owner: json['owner'] != null
          ? User.fromJson(json['owner'] as Map<String, dynamic>)
          : null,
      guide: json['guide'] != null
          ? User.fromJson(json['guide'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'guide_id': guideId,
      'title': title,
      'location': location,
      'date': date,
      'start_time': startTime,
      'end_time': endTime,
      'traveler_count': travelerCount,
      'fee': fee,
      'language': language,
      'attractions': attractions,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'owner': owner?.toJson(),
      'guide': guide?.toJson(),
    };
  }
}
