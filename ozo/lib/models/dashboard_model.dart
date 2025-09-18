class DashboardStats {
  final List<UserTypeCount> userTypeCount;
  final List<LastAddedUser> lastAddedUsers;
  final WalletBalance walletBalance;
  final int totalCustomersCount;

  DashboardStats({
    required this.userTypeCount, 
    required this.lastAddedUsers,
    required this.walletBalance,
    required this.totalCustomersCount,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      userTypeCount: List<UserTypeCount>.from(
          (json['userTypeCount'] ?? []).map((x) => UserTypeCount.fromJson(x))),
      lastAddedUsers: List<LastAddedUser>.from(
          (json['lastAddedUsers'] ?? []).map((x) => LastAddedUser.fromJson(x))),
      walletBalance: WalletBalance.fromJson(json['walletBalance'] ?? {}),
      totalCustomersCount: _parseToInt(json['totalCustomersCount']),
    );
  }

  // Helper method to safely convert dynamic numbers to int
  static int _parseToInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  // Helper method to safely convert dynamic numbers to double
  static double _parseToDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}

class WalletBalance {
  final int totalAmount;
  final int usedAmount;
  final int remainingAmount;

  WalletBalance({
    required this.totalAmount,
    required this.usedAmount,
    required this.remainingAmount,
  });

  factory WalletBalance.fromJson(Map<String, dynamic> json) {
    return WalletBalance(
      totalAmount: DashboardStats._parseToInt(json['totalAmount']),
      usedAmount: DashboardStats._parseToInt(json['usedAmount']),
      remainingAmount: DashboardStats._parseToInt(json['remainingAmount']),
    );
  }
}

class UserTypeCount {
  final String type;
  final int count;

  UserTypeCount({required this.type, required this.count});

  factory UserTypeCount.fromJson(Map<String, dynamic> json) {
    return UserTypeCount(
      type: json['type'] ?? '',
      count: DashboardStats._parseToInt(json['count']),
    );
  }
}

class LastAddedUser {
  final String id;
  final String customerId;
  final String warrantyKey;
  final int status;
  final CustomerDetails customerDetails;
  final ProductDetails productDetails;
  final WarrantyDetails warrantyDetails;
  final Dates dates;
  final bool isActive;
  final String notes;

  LastAddedUser({
    required this.id,
    required this.customerId,
    required this.warrantyKey,
    required this.status,
    required this.customerDetails,
    required this.productDetails,
    required this.warrantyDetails,
    required this.dates,
    required this.isActive,
    required this.notes,
  });

  factory LastAddedUser.fromJson(Map<String, dynamic> json) {
    return LastAddedUser(
      id: json['_id'] ?? '',
      customerId: json['customerId'] ?? '',
      warrantyKey: json['warrantyKey'] ?? '',
      status: DashboardStats._parseToInt(json['status']),
      customerDetails: CustomerDetails.fromJson(json['customerDetails'] ?? {}),
      productDetails: ProductDetails.fromJson(json['productDetails'] ?? {}),
      warrantyDetails: WarrantyDetails.fromJson(json['warrantyDetails'] ?? {}),
      dates: Dates.fromJson(json['dates'] ?? {}),
      isActive: json['isActive'] ?? false,
      notes: json['notes'] ?? '',
    );
  }
}

class CustomerDetails {
  final String name;
  final Address? address; // Made optional since it's an object in API

  CustomerDetails({required this.name, this.address});

  factory CustomerDetails.fromJson(Map<String, dynamic> json) {
    return CustomerDetails(
      name: json['name'] ?? '',
      address: json['address'] != null ? Address.fromJson(json['address']) : null,
    );
  }
}

class Address {
  final String city;
  final String state;

  Address({required this.city, required this.state});

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      city: json['city'] ?? '',
      state: json['state'] ?? '',
    );
  }
}

class ProductDetails {
  final String modelName;
  final String category;

  ProductDetails({required this.modelName, required this.category});

  factory ProductDetails.fromJson(Map<String, dynamic> json) {
    return ProductDetails(
      modelName: json['modelName'] ?? '',
      category: json['category'] ?? '',
    );
  }
}

class WarrantyDetails {
  final int warrantyPeriod;
  final double premiumAmount; // Changed from int to double

  WarrantyDetails({required this.warrantyPeriod, required this.premiumAmount});

  factory WarrantyDetails.fromJson(Map<String, dynamic> json) {
    return WarrantyDetails(
      warrantyPeriod: DashboardStats._parseToInt(json['warrantyPeriod']),
      premiumAmount: DashboardStats._parseToDouble(json['premiumAmount']), // Use double parser
    );
  }
}

class Dates {
  final String createdDate;

  Dates({required this.createdDate});

  factory Dates.fromJson(Map<String, dynamic> json) {
    return Dates(
      createdDate: json['createdDate'] ?? '',
    );
  }
}