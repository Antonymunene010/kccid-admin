class User {
  final String id;
  final String? email;
  final String? phone;
  final String? name;
  final String? preferredUsername;
  final String status;
  final bool emailVerified;
  final bool phoneVerified;
  final bool mfaEnabled;
  final DateTime? lastLoginAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<AuthIdentity> identities;
  final List<String> roles;
  final List<String> permissions;
  final List<ConnectedApp> connectedApps;

  User({
    required this.id,
    this.email,
    this.phone,
    this.name,
    this.preferredUsername,
    required this.status,
    required this.emailVerified,
    required this.phoneVerified,
    required this.mfaEnabled,
    this.lastLoginAt,
    required this.createdAt,
    required this.updatedAt,
    this.identities = const [],
    this.roles = const [],
    this.permissions = const [],
    this.connectedApps = const [],
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: (json['kcc_user_id'] ?? json['id'] ?? '') as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      name: (json['display_name'] ?? json['name']) as String?,
      preferredUsername: (json['preferred_username'] ?? json['handle']) as String?,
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
      roles: (json['roles'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          (json['role'] != null ? [json['role'] as String] : (json['admin_role'] != null ? [json['admin_role'] as String] : [])),
      permissions: (json['permissions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      connectedApps: (json['connected_apps'] as List<dynamic>?)
              ?.map((e) => ConnectedApp.fromJson(e as Map<String, dynamic>))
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
      'preferred_username': preferredUsername,
      'status': status,
      'email_verified': emailVerified,
      'phone_verified': phoneVerified,
      'mfa_enabled': mfaEnabled,
      'last_login_at': lastLoginAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'identities': identities.map((e) => e.toJson()).toList(),
      'roles': roles,
      'connected_apps': connectedApps.map((e) => e.toJson()).toList(),
    };
  }

  String get displayName => name ?? email ?? phone ?? 'Unknown';

  String? get handle => preferredUsername;

  String get role => roles.isNotEmpty ? roles.first : '';

  bool hasPermission(String permission) {
    if (isSuperAdmin) return true;
    return permissions.contains(permission);
  }

  bool hasAnyPermission(List<String> perms) {
    if (isSuperAdmin) return true;
    return perms.any((p) => permissions.contains(p));
  }

  bool get isSuperAdmin =>
      roles.any((r) => r == 'super_admin' || r == 'platform_owner');

  bool get canViewUsers => hasPermission('users:view');
  bool get canManageUsers => hasPermission('users:manage');
  bool get canResetPassword => hasPermission('users:reset_password');
  bool get canAssignRole => hasPermission('users:role');
  bool get canDeleteUsers => hasPermission('users:delete');

  bool get canViewClients => hasPermission('clients:view');
  bool get canManageClients => hasPermission('clients:manage');
  bool get canRotateClientSecret => hasPermission('clients:secret_rotate');

  bool get canViewSessions => hasPermission('sessions:view');
  bool get canRevokeSessions => hasPermission('sessions:revoke');

  bool get canViewSecurity => hasPermission('security:view');
  bool get canResolveAlerts => hasPermission('security:resolve_alerts');
  bool get canBlockIp => hasPermission('security:ip_block');

  bool get canViewAudit => hasPermission('audit:view');
  bool get canExportAudit => hasPermission('audit:export');

  bool get canCustomizeRoles => hasPermission('roles:customize');
  bool get canManageSettings => hasPermission('settings:manage');
  bool get canManageAdmins => canAssignRole || canDeleteUsers || isSuperAdmin;

  bool get hasMultipleApps => connectedApps.length > 1;

  List<String> get connectedAppNames =>
      connectedApps.map((a) => a.displayName).toList();
  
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

class ConnectedApp {
  final String clientId;
  final String displayName;

  ConnectedApp({required this.clientId, required this.displayName});

  factory ConnectedApp.fromJson(Map<String, dynamic> json) => ConnectedApp(
    clientId: json['client_id'] as String? ?? '',
    displayName: json['display_name'] as String? ?? json['client_id'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'client_id': clientId,
    'display_name': displayName,
  };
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
