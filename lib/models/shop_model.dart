class Shop {
  final String id;
  final String name;
  final String ownerName;
  final String email;
  final String phone;
  final String address;
  final String logoUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isPremium;
  final String subscriptionType; // 'free', 'monthly', 'half_yearly', 'yearly'
  final DateTime? subscriptionExpiry;

  Shop({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.email,
    required this.phone,
    required this.address,
    required this.logoUrl,
    required this.createdAt,
    required this.updatedAt,
    this.isPremium = false,
    this.subscriptionType = 'free',
    this.subscriptionExpiry,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'ownerName': ownerName,
      'email': email,
      'phone': phone,
      'address': address,
      'logoUrl': logoUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isPremium': isPremium,
      'subscriptionType': subscriptionType,
      'subscriptionExpiry': subscriptionExpiry?.toIso8601String(),
    };
  }

  factory Shop.fromJson(Map<String, dynamic> json) {
    return Shop(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      ownerName: json['ownerName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      logoUrl: json['logoUrl'] ?? '',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
      isPremium: json['isPremium'] ?? false,
      subscriptionType: json['subscriptionType'] ?? 'free',
      subscriptionExpiry: json['subscriptionExpiry'] != null 
          ? DateTime.parse(json['subscriptionExpiry']) 
          : null,
    );
  }

  Shop copyWith({
    String? id,
    String? name,
    String? ownerName,
    String? email,
    String? phone,
    String? address,
    String? logoUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isPremium,
    String? subscriptionType,
    DateTime? subscriptionExpiry,
  }) {
    return Shop(
      id: id ?? this.id,
      name: name ?? this.name,
      ownerName: ownerName ?? this.ownerName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      logoUrl: logoUrl ?? this.logoUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPremium: isPremium ?? this.isPremium,
      subscriptionType: subscriptionType ?? this.subscriptionType,
      subscriptionExpiry: subscriptionExpiry ?? this.subscriptionExpiry,
    );
  }
}

