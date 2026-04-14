class UserModel {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String role; // 'buyer' or 'seller'
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final bool isActive;
  final String? profilePicture;
  final DateTime createdAt;
  final UserProfile? profile;

  UserModel({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.role,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
    this.isActive = true,
    this.profilePicture,
    required this.createdAt,
    this.profile,
  });

  String get fullName => '$firstName $lastName';
  bool get isSeller => role == 'seller' || role == 'both';
  bool get isBuyer => role == 'buyer' || role == 'both';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      email: json['email'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      role: json['user_type'] ?? json['role'] ?? 'buyer', // Backend uses 'user_type'
      isEmailVerified: json['is_verified'] ?? false,
      isPhoneVerified: json['is_verified'] ?? false,
      isActive: json['is_active'] ?? true,
      profilePicture: json['profile_picture'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      profile: json['profile'] != null ? UserProfile.fromJson(json['profile']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'phone_number': phoneNumber,
      'role': role,
      'is_email_verified': isEmailVerified,
      'is_phone_verified': isPhoneVerified,
      'is_active': isActive,
      'profile_picture': profilePicture,
      'created_at': createdAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? role,
    bool? isEmailVerified,
    bool? isPhoneVerified,
    bool? isActive,
    String? profilePicture,
    DateTime? createdAt,
    UserProfile? profile,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      isActive: isActive ?? this.isActive,
      profilePicture: profilePicture ?? this.profilePicture,
      createdAt: createdAt ?? this.createdAt,
      profile: profile ?? this.profile,
    );
  }
}

class UserProfile {
  final String? bio;
  final String? businessName;
  final String? businessLocation;
  final String? businessLicense;
  final double rating;
  final int totalRatings;
  final int totalSales;
  final int totalPurchases;

  UserProfile({
    this.bio,
    this.businessName,
    this.businessLocation,
    this.businessLicense,
    this.rating = 0.0,
    this.totalRatings = 0,
    this.totalSales = 0,
    this.totalPurchases = 0,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      bio: json['bio'],
      businessName: json['business_name'],
      businessLocation: json['business_location'],
      businessLicense: json['business_license'] ?? json['business_registration'],
      rating: double.tryParse(json['rating']?.toString() ?? '0.0') ?? 0.0,
      totalRatings: json['total_ratings'] ?? json['total_reviews'] ?? 0,
      totalSales: json['total_sales'] ?? 0,
      totalPurchases: json['total_purchases'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bio': bio,
      'business_name': businessName,
      'business_location': businessLocation,
      'business_license': businessLicense,
      'rating': rating,
      'total_ratings': totalRatings,
      'total_sales': totalSales,
      'total_purchases': totalPurchases,
    };
  }
}
