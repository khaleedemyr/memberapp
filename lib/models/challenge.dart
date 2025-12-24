import 'dart:convert';

class Challenge {
  final int id;
  final String title;
  final String? description;
  final String? image;
  final int? pointsReward;
  final String? startDate;
  final String? endDate;
  final String? validUntil;
  final String? challengeTypeId;
  final int? validityPeriodDays;
  final Map<String, dynamic>? rules;
  final Map<String, dynamic>? progress;
  final bool challengeAllOutlets;
  final List<Map<String, dynamic>> challengeOutlets;

  Challenge({
    required this.id,
    required this.title,
    this.description,
    this.image,
    this.pointsReward,
    this.startDate,
    this.endDate,
    this.validUntil,
    this.challengeTypeId,
    this.validityPeriodDays,
    this.rules,
    this.progress,
    this.challengeAllOutlets = true,
    this.challengeOutlets = const [],
  });

  factory Challenge.fromJson(Map<String, dynamic> json) {
    // Parse challenge outlets list
    List<Map<String, dynamic>> challengeOutletsList = [];
    if (json['challenge_outlets'] != null && json['challenge_outlets'] is List) {
      challengeOutletsList = (json['challenge_outlets'] as List).map((outlet) {
        if (outlet is Map<String, dynamic>) {
          return outlet;
        }
        return <String, dynamic>{};
      }).toList();
    }
    
    return Challenge(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String?,
      image: json['image'] as String?,
      pointsReward: json['points_reward'] as int?,
      startDate: json['start_date'] as String?,
      endDate: json['end_date'] as String?,
      validUntil: json['valid_until'] as String?,
      challengeTypeId: json['challenge_type_id'] as String?,
      validityPeriodDays: json['validity_period_days'] as int?,
      rules: json['rules'] != null 
          ? (json['rules'] is String 
              ? (jsonDecode(json['rules']) as Map<String, dynamic>?)
              : (json['rules'] is Map 
                  ? Map<String, dynamic>.from(json['rules'])
                  : null))
          : null,
      progress: json['progress'] != null 
          ? (json['progress'] is Map 
              ? Map<String, dynamic>.from(json['progress'])
              : null)
          : (json['member_progress'] != null
              ? (json['member_progress'] is Map
                  ? Map<String, dynamic>.from(json['member_progress'])
                  : null)
              : null),
      challengeAllOutlets: json['challenge_all_outlets'] as bool? ?? true,
      challengeOutlets: challengeOutletsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image': image,
      'points_reward': pointsReward,
      'start_date': startDate,
      'end_date': endDate,
      'valid_until': validUntil,
      'challenge_type_id': challengeTypeId,
      'validity_period_days': validityPeriodDays,
      'rules': rules,
      'progress': progress,
      'challenge_all_outlets': challengeAllOutlets,
      'challenge_outlets': challengeOutlets,
    };
  }
}

