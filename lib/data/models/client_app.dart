class ClientApp {
  final String id;
  final String name;
  final String clientId;
  final String? description;
  final List<String> redirectUris;
  final List<String> scopes;
  final String status;
  final String environment;
  final int activeUsers;
  final int authRequestsToday;
  final double failureRate;
  final DateTime? lastUsedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  ClientApp({
    required this.id,
    required this.name,
    required this.clientId,
    this.description,
    this.redirectUris = const [],
    this.scopes = const [],
    required this.status,
    required this.environment,
    this.activeUsers = 0,
    this.authRequestsToday = 0,
    this.failureRate = 0.0,
    this.lastUsedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ClientApp.fromJson(Map<String, dynamic> json) {
    return ClientApp(
      id: (json['id'] ?? json['client_id'] ?? '') as String,
      name: (json['name'] ?? json['client_id'] ?? '') as String,
      clientId: (json['client_id'] ?? json['id'] ?? '') as String,
      description: json['description'] as String?,
      redirectUris: (json['redirect_uris'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      scopes: (json['scopes'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      status: json['status'] as String? ?? 'active',
      environment: json['environment'] as String? ?? 'production',
      activeUsers: (json['active_users'] ?? json['user_count'] ?? 0) as int,
      authRequestsToday: (json['auth_requests_today'] ?? json['auth_requests_30d'] ?? 0) as int,
      failureRate: (json['failure_rate'] as num?)?.toDouble() ?? 0.0,
      lastUsedAt: json['last_used_at'] != null
          ? DateTime.tryParse(json['last_used_at'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'client_id': clientId,
      'description': description,
      'redirect_uris': redirectUris,
      'scopes': scopes,
      'status': status,
      'environment': environment,
      'active_users': activeUsers,
      'auth_requests_today': authRequestsToday,
      'failure_rate': failureRate,
      'last_used_at': lastUsedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get statusLabel {
    switch (status) {
      case 'active':
        return 'Active';
      case 'inactive':
        return 'Inactive';
      case 'suspended':
        return 'Suspended';
      default:
        return status;
    }
  }

  String get environmentLabel {
    switch (environment) {
      case 'production':
        return 'Production';
      case 'staging':
        return 'Staging';
      case 'development':
        return 'Development';
      default:
        return environment;
    }
  }
}
