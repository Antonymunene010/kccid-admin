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
  final List<ConnectedClient> clients;
  final int clientCount;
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
    this.clients = const [],
    this.clientCount = 0,
    this.roles = const [],
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: (json['kcc_user_id'] ?? json['id'] ?? '') as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      name: (json['display_name'] ?? json['name']) as String?,
      status: json['status'] as String? ?? 'active',
      emailVerified: json['email_verified'] as bool? ?? false,
      phoneVerified: json['phone_verified'] as bool? ?? false,
      mfaEnabled: json['mfa_enabled'] as bool? ?? false,
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.tryParse(json['last_login_at'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      identities: (json['identities'] as List<dynamic>?)
              ?.map((e) => AuthIdentity.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      clients: (json['clients'] as List<dynamic>?)
              ?.map((e) => ConnectedClient.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      clientCount: json['client_count'] as int? ??
          (json['clients'] as List<dynamic>?)?.length ??
          0,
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
      'clients': clients.map((e) => e.toJson()).toList(),
      'client_count': clientCount,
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
  final String? providerName;
  final String? status;
  final String? providerUserId;
  final DateTime createdAt;

  AuthIdentity({
    required this.id,
    required this.provider,
    this.providerName,
    this.status,
    this.providerUserId,
    required this.createdAt,
  });

  factory AuthIdentity.fromJson(Map<String, dynamic> json) {
    return AuthIdentity(
      id: json['id'] as String,
      provider: json['provider'] as String,
      providerName: json['provider_name'] as String?,
      status: json['status'] as String?,
      providerUserId: json['provider_user_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'provider': provider,
      'provider_name': providerName,
      'status': status,
      'provider_user_id': providerUserId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get providerLabel => providerName ?? provider;
}

class ConnectedClient {
  final String id;
  final String clientId;
  final String name;
  final String status;
  final String? role;
  final String? tokenType;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ConnectedClient({
    required this.id,
    required this.clientId,
    required this.name,
    required this.status,
    this.role,
    this.tokenType,
    this.createdAt,
    this.updatedAt,
  });

  factory ConnectedClient.fromJson(Map<String, dynamic> json) {
    return ConnectedClient(
      id: json['id'] as String,
      clientId: json['client_id'] as String,
      name: (json['name'] ?? json['client_id']) as String,
      status: json['status'] as String? ?? 'active',
      role: json['role'] as String?,
      tokenType: json['token_type'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'name': name,
      'status': status,
      'role': role,
      'token_type': tokenType,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
