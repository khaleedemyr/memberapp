class PointEarning {
  final int id;
  final int memberId;
  final int pointTransactionId;
  final int pointAmount;
  final int remainingPoints;
  final String earnedAt;
  final String expiresAt;
  final bool isExpired;
  final String? expiredAt;
  final bool isFullyRedeemed;

  PointEarning({
    required this.id,
    required this.memberId,
    required this.pointTransactionId,
    required this.pointAmount,
    required this.remainingPoints,
    required this.earnedAt,
    required this.expiresAt,
    required this.isExpired,
    this.expiredAt,
    required this.isFullyRedeemed,
  });

  factory PointEarning.fromJson(Map<String, dynamic> json) {
    return PointEarning(
      id: json['id'] as int,
      memberId: json['member_id'] as int,
      pointTransactionId: json['point_transaction_id'] as int,
      pointAmount: json['point_amount'] as int,
      remainingPoints: json['remaining_points'] as int,
      earnedAt: json['earned_at'] as String,
      expiresAt: json['expires_at'] as String,
      isExpired: json['is_expired'] == 1 || json['is_expired'] == true,
      expiredAt: json['expired_at'] as String?,
      isFullyRedeemed: json['is_fully_redeemed'] == 1 || json['is_fully_redeemed'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'member_id': memberId,
      'point_transaction_id': pointTransactionId,
      'point_amount': pointAmount,
      'remaining_points': remainingPoints,
      'earned_at': earnedAt,
      'expires_at': expiresAt,
      'is_expired': isExpired,
      'expired_at': expiredAt,
      'is_fully_redeemed': isFullyRedeemed,
    };
  }
}

