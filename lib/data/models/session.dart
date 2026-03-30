class UserSession {
  final String id;
  final String userId;
  final String? userEmail;
  final String? clientId;
  final String? clientName;
  final String? ipAddress;
  final String? userAgent;
  final String? browser;
  final String? os;
  final String? device;
  final String? region;
  final bool isActive;
  final DateTime? lastActivityAt;
  final DateTime createdAt;
  final DateTime? expiresAt;

  UserSession({
    required this.id,
    required this.userId,
    this.userEmail,
    this.clientId,
    this.clientName,
    this.ipAddress,
    this.userAgent,
    this.browser,
    this.os,
    this.device,
    this.region,
    required this.isActive,
    this.lastActivityAt,
    required this.createdAt,
    this.expiresAt,
  });

  factory UserSession.fromJson(Map<String, dynamic> json) {
    return UserSession(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      userEmail: json['user_email'] as String?,
      clientId: json['client_id'] as String?,
      clientName: json['client_name'] as String?,
      ipAddress: json['ip_address'] as String?,
      userAgent: json['user_agent'] as String?,
      browser: json['browser'] as String?,
      os: json['os'] as String?,
      device: json['device'] as String?,
      region: json['region'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      lastActivityAt: json['last_activity_at'] != null
          ? DateTime.parse(json['last_activity_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'user_email': userEmail,
      'client_id': clientId,
      'client_name': clientName,
      'ip_address': ipAddress,
      'user_agent': userAgent,
      'browser': browser,
      'os': os,
      'device': device,
      'region': region,
      'is_active': isActive,
      'last_activity_at': lastActivityAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'expires_at': expiresAt?.toIso8601String(),
    };
  }

  String get deviceDisplay {
    final parts = <String>[];
    if (browser != null) parts.add(browser!);
    if (os != null) parts.add(os!);
    if (device != null) parts.add(device!);
    return parts.isNotEmpty ? parts.join(' / ') : 'Unknown Device';
  }

  String get statusLabel => isActive ? 'Active' : 'Expired';

  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }
}
