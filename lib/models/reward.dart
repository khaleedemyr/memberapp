class Reward {
  final dynamic id; // Can be int or string (for challenge rewards)
  final int? itemId; // Can be null for point rewards
  final String itemName;
  final int pointsRequired;
  final String pointsDisplay;
  final String? image;
  final String? sku;
  final String? categoryName;
  final String? subCategoryName;
  final String? categoryDisplay;
  final String? serialCode;
  final String? description;
  final bool isChallengeReward;
  final int? challengeId;
  final String? challengeTitle;
  final bool canRedeem;
  final bool allOutlets;
  final List<Map<String, dynamic>> outlets;
  final String? rewardRedeemedAt; // When challenge reward was redeemed
  final String? rewardExpiresAt; // When challenge reward expires
  final bool isExpired; // Whether challenge reward is expired
  final String? redeemedOutletName; // Outlet name where reward was redeemed

  Reward({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.pointsRequired,
    required this.pointsDisplay,
    this.image,
    this.sku,
    this.categoryName,
    this.subCategoryName,
    this.categoryDisplay,
    this.serialCode,
    this.description,
    this.isChallengeReward = false,
    this.challengeId,
    this.challengeTitle,
    this.canRedeem = false,
    this.allOutlets = true,
    this.outlets = const [],
    this.rewardRedeemedAt,
    this.rewardExpiresAt,
    this.isExpired = false,
    this.redeemedOutletName,
  });

  factory Reward.fromJson(Map<String, dynamic> json) {
    // Parse outlets list
    List<Map<String, dynamic>> outletsList = [];
    if (json['outlets'] != null && json['outlets'] is List) {
      outletsList = (json['outlets'] as List).map((outlet) {
        if (outlet is Map<String, dynamic>) {
          return outlet;
        }
        return <String, dynamic>{};
      }).toList();
    }
    
    // Parse all_outlets
    // IMPORTANT: If outlets list is not empty, then all_outlets must be false
    // This ensures that if there are specific outlets, we show them instead of "All Outlets"
    bool allOutletsValue = true;
    if (outletsList.isNotEmpty) {
      // If outlets list is not empty, it means reward is only available at specific outlets
      allOutletsValue = false;
    } else if (json['all_outlets'] != null) {
      // If outlets list is empty, use the value from API
      allOutletsValue = json['all_outlets'] as bool? ?? true;
    }
    
    return Reward(
      id: json['id'], // Can be int or string
      itemId: json['item_id'] as int?, // Can be null for point rewards
      itemName: json['item_name'] as String,
      pointsRequired: json['points_required'] as int? ?? 0,
      pointsDisplay: json['points_display'] as String? ?? 'FREE',
      image: json['image'] as String?,
      sku: json['sku'] as String?,
      categoryName: json['category_name'] as String?,
      subCategoryName: json['sub_category_name'] as String?,
      categoryDisplay: json['category_display'] as String?,
      serialCode: json['serial_code'] as String?,
      description: json['description'] as String?,
      isChallengeReward: json['is_challenge_reward'] as bool? ?? false,
      challengeId: json['challenge_id'] as int?,
      challengeTitle: json['challenge_title'] as String?,
      canRedeem: json['can_redeem'] as bool? ?? false,
      allOutlets: allOutletsValue,
      outlets: outletsList,
      rewardRedeemedAt: json['reward_redeemed_at'] as String?,
      rewardExpiresAt: json['reward_expires_at'] as String?,
      isExpired: json['is_expired'] as bool? ?? false,
      redeemedOutletName: json['redeemed_outlet_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'item_id': itemId,
      'item_name': itemName,
      'points_required': pointsRequired,
      'points_display': pointsDisplay,
      'image': image,
      'sku': sku,
      'category_name': categoryName,
      'sub_category_name': subCategoryName,
      'category_display': categoryDisplay,
      'serial_code': serialCode,
      'description': description,
      'is_challenge_reward': isChallengeReward,
      'challenge_id': challengeId,
      'challenge_title': challengeTitle,
      'can_redeem': canRedeem,
      'all_outlets': allOutlets,
      'outlets': outlets,
      'reward_redeemed_at': rewardRedeemedAt,
      'reward_expires_at': rewardExpiresAt,
      'is_expired': isExpired,
      'redeemed_outlet_name': redeemedOutletName,
    };
  }
}

