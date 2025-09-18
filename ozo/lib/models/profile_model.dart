class Address {
  final String street, city, state, country, zipCode;

  Address({
    required this.street,
    required this.city,
    required this.state,
    required this.country,
    required this.zipCode,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      street: json['street'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      country: json['country'] ?? '',
      zipCode: json['zipCode'] ?? '',
    );
  }
}

class WalletBalance {
  final int totalAmount, usedAmount, remainingAmount;

  WalletBalance({
    required this.totalAmount,
    required this.usedAmount,
    required this.remainingAmount,
  });

  factory WalletBalance.fromJson(Map<String, dynamic> json) {
    return WalletBalance(
      totalAmount: json['totalAmount'] ?? 0,
      usedAmount: json['usedAmount'] ?? 0,
      remainingAmount: json['remainingAmount'] ?? 0,
    );
  }
}

class EWarrantyStats {
  final int totalWarranties, activeWarranties, expiredWarranties, claimedWarranties, totalPremiumCollected;
  final String? lastWarrantyDate;

  EWarrantyStats({
    required this.totalWarranties,
    required this.activeWarranties,
    required this.expiredWarranties,
    required this.claimedWarranties,
    required this.totalPremiumCollected,
    this.lastWarrantyDate,
  });

  factory EWarrantyStats.fromJson(Map<String, dynamic> json) {
    return EWarrantyStats(
      totalWarranties: json['totalWarranties'] ?? 0,
      activeWarranties: json['activeWarranties'] ?? 0,
      expiredWarranties: json['expiredWarranties'] ?? 0,
      claimedWarranties: json['claimedWarranties'] ?? 0,
      totalPremiumCollected: json['totalPremiumCollected'] ?? 0,
      lastWarrantyDate: json['lastWarrantyDate'],
    );
  }
}

class Permissions {
  final bool canCreateUser, canEditUser, canViewReports, canManageKeys;

  Permissions({
    required this.canCreateUser,
    required this.canEditUser,
    required this.canViewReports,
    required this.canManageKeys,
  });

  factory Permissions.fromJson(Map<String, dynamic> json) {
    return Permissions(
      canCreateUser: json['canCreateUser'] ?? false,
      canEditUser: json['canEditUser'] ?? false,
      canViewReports: json['canViewReports'] ?? false,
      canManageKeys: json['canManageKeys'] ?? false,
    );
  }
}

class Colours {
  final String primaryColour;
  final String secondaryColour;
  final String tertiaryColour;
  final String bgColour;
  final String primaryCard;
  final String secondaryCard;
  final String sideBg;
  final String textPrimary;
  final String textSecondary;

  Colours({
    required this.primaryColour,
    required this.secondaryColour,
    required this.tertiaryColour,
    required this.bgColour,
    required this.primaryCard,
    required this.secondaryCard,
    required this.sideBg,
    required this.textPrimary,
    required this.textSecondary,
  });

  factory Colours.fromJson(Map<String, dynamic> json) {
    return Colours(
      primaryColour: json['primaryColour'] ?? '',
      secondaryColour: json['secondaryColour'] ?? '',
      tertiaryColour: json['tertiaryColour'] ?? '',
      bgColour: json['bgColour'] ?? '',
      primaryCard: json['primaryCard'] ?? '',
      secondaryCard: json['secondaryCard'] ?? '',
      sideBg: json['sideBg'] ?? '',
      textPrimary: json['textPrimary'] ?? '',
      textSecondary: json['textSecondary'] ?? '',
    );
  }
}

class Theme {
  final Colours colours;

  Theme({required this.colours});

  factory Theme.fromJson(Map<String, dynamic> json) {
    return Theme(
      colours: Colours.fromJson(json['colours'] ?? {}),
    );
  }
}

class Settings {
  final Theme theme;
  final Map<String, int> bonusPercentages;
  final String timezone;
  final String currency;
  final List<dynamic> customFields;
  final String domain;
  final String customerDomain;
  final String logo;
  final String displayName;
  final String keyName;

  Settings({
    required this.theme,
    required this.bonusPercentages,
    required this.timezone,
    required this.currency,
    required this.customFields,
    required this.domain,
    required this.customerDomain,
    required this.logo,
    required this.displayName,
    required this.keyName,
  });

  factory Settings.fromJson(Map<String, dynamic> json) {
    return Settings(
      theme: Theme.fromJson(json['theme'] ?? {}),
      bonusPercentages: Map<String, int>.from(json['bonusPercentages'] ?? {}),
      timezone: json['timezone'] ?? '',
      currency: json['currency'] ?? '',
      customFields: json['customFields'] ?? [],
      domain: json['domain'] ?? '',
      customerDomain: json['customerDomain'] ?? '',
      logo: json['logo'] ?? '',
      displayName: json['displayName'] ?? '',
      keyName: json['keyName'] ?? '',
    );
  }
}

class Company {
  final String name;
  final String email;
  final String phone;
  final Address address;
  final WalletBalance walletBalance;
  final Settings settings;
  final String companyId;
  final String companyType;
  final String? parentCompanyId;
  final bool isActive;
  final String createdBy;
  final String createdAt;
  final String updatedAt;

  Company({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.walletBalance,
    required this.settings,
    required this.companyId,
    required this.companyType,
    this.parentCompanyId,
    required this.isActive,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: Address.fromJson(json['address'] ?? {}),
      walletBalance: WalletBalance.fromJson(json['walletBalance'] ?? {}),
      settings: Settings.fromJson(json['settings'] ?? {}),
      companyId: json['companyId'] ?? '',
      companyType: json['companyType'] ?? '',
      parentCompanyId: json['parentCompanyId'],
      isActive: json['isActive'] ?? false,
      createdBy: json['createdBy'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }
}

class User {
  final String name, email, phone;
  final Address address; 
  final WalletBalance walletBalance;
  final EWarrantyStats eWarrantyStats;
  final Permissions permissions;
  final Company company;
  final String userId, companyId, userType;
  final String? alternatePhone, parentUserId;
  final bool isActive;
  final int hierarchyLevel;
  final String createdBy;
  final String? lastLoginAt;
  final String createdAt, updatedAt;

  User({
    required this.name,
    required this.email,
    required this.phone,
    required this.address, 
    required this.walletBalance,
    required this.eWarrantyStats,
    required this.permissions,
    required this.company,
    required this.userId,
    required this.companyId,
    required this.userType,
    this.alternatePhone,
    this.parentUserId,
    required this.isActive,
    required this.hierarchyLevel,
    required this.createdBy,
    this.lastLoginAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: Address.fromJson(json['address'] ?? {}),
      walletBalance: WalletBalance.fromJson(json['walletBalance'] ?? {}),
      eWarrantyStats: EWarrantyStats.fromJson(json['eWarrantyStats'] ?? {}),
      permissions: Permissions.fromJson(json['permissions'] ?? {}),
      company: Company.fromJson(json['company'] ?? {}),
      userId: json['userId'] ?? '',
      companyId: json['companyId'] ?? '',
      userType: json['userType'] ?? '',
      alternatePhone: json['alternatePhone'],
      parentUserId: json['parentUserId'],
      isActive: json['isActive'] ?? false,
      hierarchyLevel: json['hierarchyLevel'] ?? 0,
      createdBy: json['createdBy'] ?? '',
      lastLoginAt: json['lastLoginAt'],
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }
}
