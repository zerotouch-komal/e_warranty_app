class WalletAllocationSummary {
  final int baseAmount;
  final int bonusAmount;
  final int bonusPercentage;
  final int totalReceived;
  final bool fundedByMainCompany;
  final String targetUserType;

  WalletAllocationSummary({
    required this.baseAmount,
    required this.bonusAmount,
    required this.bonusPercentage,
    required this.totalReceived,
    required this.fundedByMainCompany,
    required this.targetUserType,
  });

  factory WalletAllocationSummary.fromJson(Map<String, dynamic> json) {
    return WalletAllocationSummary(
      baseAmount: json['baseAmount'] as int? ?? 0,
      bonusAmount: json['bonusAmount'] as int? ?? 0,
      bonusPercentage: json['bonusPercentage'] as int? ?? 0,
      totalReceived: json['totalReceived'] as int? ?? 0,
      fundedByMainCompany: json['fundedByMainCompany'] as bool? ?? false,
      targetUserType: json['targetUserType'] as String? ?? 'Unknown',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'baseAmount': baseAmount,
      'bonusAmount': bonusAmount,
      'bonusPercentage': bonusPercentage,
      'totalReceived': totalReceived,
      'fundedByMainCompany': fundedByMainCompany,
      'targetUserType': targetUserType,
    };
  }
}

class WalletAllocationResponse {
  final bool success;
  final String message;
  final WalletRecord? walletRecord;
  final bool? preview;
  final WalletAllocationSummary? summary;

  WalletAllocationResponse({
    required this.success,
    required this.message,
    this.walletRecord,
    this.preview,
    this.summary,
  });

  factory WalletAllocationResponse.fromJson(Map<String, dynamic> json) {
    try {
      print('🔄 Parsing WalletAllocationResponse from: $json');
      final data = json['data'] as Map<String, dynamic>?;
      
      final response = WalletAllocationResponse(
        success: json['success'] as bool? ?? false,
        message: json['message'] as String? ?? '',
        preview: data?['preview'] as bool?,
        summary: data?['summary'] != null 
            ? WalletAllocationSummary.fromJson(data!['summary'] as Map<String, dynamic>)
            : null,
        walletRecord: data?['keyRecord'] != null
            ? WalletRecord.fromJson(data!['keyRecord'] as Map<String, dynamic>)
            : null,
      );
      
      return response;
    } catch (e) {
      throw FormatException('Failed to parse WalletAllocationResponse: $e');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': {
        'preview': preview,
        'summary': summary?.toJson(),
        'keyRecord': walletRecord?.toJson(),
      },
    };
  }
}

class WalletRecord {
  final String transactionId;
  final String companyId;
  final String transactionType;
  final String fromUserId;
  final String toUserId;
  final int amount;
  final bool isActive;
  final bool isRestrictedOperation;
  final String transactionDate;

  WalletRecord({
    required this.transactionId,
    required this.companyId,
    required this.transactionType,
    required this.fromUserId,
    required this.toUserId,
    required this.amount,
    required this.isActive,
    required this.isRestrictedOperation,
    required this.transactionDate,
  });

  factory WalletRecord.fromJson(Map<String, dynamic> json) {
    try {
      return WalletRecord(
        transactionId: json['transactionId'] as String? ?? '',
        companyId: json['companyId'] as String? ?? '',
        transactionType: json['transactionType'] as String? ?? '',
        fromUserId: json['fromUserId'] as String? ?? '',
        toUserId: json['toUserId'] as String? ?? '',
        amount: json['amount'] as int? ?? 0,
        isActive: json['isActive'] as bool? ?? false,
        isRestrictedOperation: json['isRestrictedOperation'] as bool? ?? false,
        transactionDate: json['transactionDate'] as String? ?? '',
      );
    } catch (e) {
      throw FormatException('Failed to parse WalletRecord: $e');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'transactionId': transactionId,
      'companyId': companyId,
      'transactionType': transactionType,
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'amount': amount,
      'isActive': isActive,
      'isRestrictedOperation': isRestrictedOperation,
      'transactionDate': transactionDate,
    };
  }
}