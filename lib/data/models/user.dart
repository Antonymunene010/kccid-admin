class User {
  final String id;
  final String? email;
  final String? phone;
  final String? name;
  final String status;
  final bool emailVerified;
  final bool phoneVerified;
  final bool mfaEnabled;
  final DateTime? lastLoginAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<AuthIdentity> identities;
  final List<String> roles;

  User({
    required this.id,
    this.email,
    this.phone,
    this.name,
    required this.status,
    required this.emailVerified,
    required this.phoneVerified,
    required this.mfaEnabled,
    this.lastLoginAt,
    required this.createdAt,
    required this.updatedAt,
    this.identities = const [],
    this.roles = const [],
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      name: json['name'] as String?,
      status: json['status'] as String? ?? 'active',
      emailVerified: json['email_verified'] as bool? ?? false,
      phoneVerified: json['phone_verified'] as bool? ?? false,
      mfaEnabled: json['mfa_enabled'] as bool? ?? false,
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.parse(json['last_login_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      identities: (json['identities'] as List<dynamic>?)
              ?.map((e) => AuthIdentity.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      roles: (json['roles'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'phone': phone,
      'name': name,
      'status': status,
      'email_verified': emailVerified,
      'phone_verified': phoneVerified,
      'mfa_enabled': mfaEnabled,
      'last_login_at': lastLoginAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'identities': identities.map((e) => e.toJson()).toList(),
      'roles': roles,
    };
  }

  String get displayName => name ?? email ?? phone ?? 'Unknown';
  
  String get statusLabel {
    switch (status) {
      case 'active':
        return 'Active';
      case 'suspended':
        return 'Suspended';
      case 'pending':
        return 'Pending';
      default:
        return status;
    }
  }
}

class AuthIdentity {
  final String id;
  final String provider;
  final String? providerUserId;
  final DateTime createdAt;

  AuthIdentity({
    required this.id,
    required this.provider,
    this.providerUserId,
    required this.createdAt,
  });

  factory AuthIdentity.fromJson(Map<String, dynamic> json) {
    return AuthIdentity(
      id: json['id'] as String,
      provider: json['provider'] as String,
      providerUserId: json['provider_user_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'provider': provider,
      'provider_user_id': providerUserId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get providerLabel {
    switch (provider) {
      case 'email':
        return 'Email/Password';
      case 'google':
        return 'Google';
      case 'apple':
        return 'Apple';
      case 'shuyi':
        return 'Shuyi (Legacy)';
      default:
        return provider;
    }
  }
}
