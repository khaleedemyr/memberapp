class PointTransaction {
  final int id;
  final int memberId;
  final String transactionType;
  final String transactionDate;
  final String? transactionDatetime;
  final int pointAmount;
  final double transactionAmount;
  final double earningRate;
  final String channel;
  final String? referenceId;
  final String? description;
  final String? expiresAt;
  final bool isExpired;
  final String? expiredAt;
  final String? outletName;
  final String? outletCode;
  final int? brandId;
  final String? brandName;
  final String? brandLogo;

  PointTransaction({
    required this.id,
    required this.memberId,
    required this.transactionType,
    required this.transactionDate,
    this.transactionDatetime,
    required this.pointAmount,
    required this.transactionAmount,
    required this.earningRate,
    required this.channel,
    this.referenceId,
    this.description,
    this.expiresAt,
    required this.isExpired,
    this.expiredAt,
    this.outletName,
    this.outletCode,
    this.brandId,
    this.brandName,
    this.brandLogo,
  });

  factory PointTransaction.fromJson(Map<String, dynamic> json) {
    // Helper function to safely convert to double
    double _toDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }
    
    // Helper function to safely convert to int
    int _toInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }
    
    return PointTransaction(
      id: json['id'] as int,
      memberId: json['member_id'] as int,
      transactionType: json['transaction_type'] as String,
      transactionDate: json['transaction_date'] as String,
      transactionDatetime: json['transaction_datetime'] as String?,
      pointAmount: _toInt(json['point_amount']),
      transactionAmount: _toDouble(json['transaction_amount']),
      earningRate: _toDouble(json['earning_rate']),
      channel: json['channel'] as String? ?? '',
      referenceId: json['reference_id'] as String?,
      description: json['description'] as String?,
      expiresAt: json['expires_at'] as String?,
      isExpired: json['is_expired'] == 1 || json['is_expired'] == true,
      expiredAt: json['expired_at'] as String?,
      outletName: json['outlet_name'] as String?,
      outletCode: json['outlet_code'] as String?,
      brandId: json['brand_id'] as int?,
      brandName: json['brand_name'] as String?,
      brandLogo: json['brand_logo'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'member_id': memberId,
      'transaction_type': transactionType,
      'transaction_date': transactionDate,
      'point_amount': pointAmount,
      'transaction_amount': transactionAmount,
      'earning_rate': earningRate,
      'channel': channel,
      'reference_id': referenceId,
      'description': description,
      'expires_at': expiresAt,
      'is_expired': isExpired,
      'expired_at': expiredAt,
      'outlet_name': outletName,
      'outlet_code': outletCode,
      'brand_id': brandId,
      'brand_name': brandName,
      'brand_logo': brandLogo,
    };
  }
}

