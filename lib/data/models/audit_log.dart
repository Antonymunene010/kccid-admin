class AuditLog {
  final String id;
  final String action;
  final String? actorId;
  final String? actorEmail;
  final String? targetType;
  final String? targetId;
  final String? targetLabel;
  final String? clientId;
  final String? ipAddress;
  final String? userAgent;
  final String? region;
  final Map<String, dynamic>? metadata;
  final bool success;
  final String? errorMessage;
  final DateTime createdAt;

  AuditLog({
    required this.id,
    required this.action,
    this.actorId,
    this.actorEmail,
    this.targetType,
    this.targetId,
    this.targetLabel,
    this.clientId,
    this.ipAddress,
    this.userAgent,
    this.region,
    this.metadata,
    required this.success,
    this.errorMessage,
    required this.createdAt,
  });

  factory AuditLog.fromJson(Map<String, dynamic> json) {
    return AuditLog(
      id: json['id'] as String,
      action: json['action'] as String,
      actorId: json['actor_id'] as String?,
      actorEmail: json['actor_email'] as String?,
      targetType: json['target_type'] as String?,
      targetId: json['target_id'] as String?,
      targetLabel: json['target_label'] as String?,
      clientId: json['client_id'] as String?,
      ipAddress: json['ip_address'] as String?,
      userAgent: json['user_agent'] as String?,
      region: json['region'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      success: json['success'] as bool? ?? true,
      errorMessage: json['error_message'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'action': action,
      'actor_id': actorId,
      'actor_email': actorEmail,
      'target_type': targetType,
      'target_id': targetId,
      'target_label': targetLabel,
      'client_id': clientId,
      'ip_address': ipAddress,
      'user_agent': userAgent,
      'region': region,
      'metadata': metadata,
      'success': success,
      'error_message': errorMessage,
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get actionLabel {
    switch (action) {
      case 'login':
        return 'User Login';
      case 'logout':
        return 'User Logout';
      case 'register':
        return 'User Registration';
      case 'password_reset':
        return 'Password Reset';
      case 'password_change':
        return 'Password Change';
      case 'mfa_enable':
        return 'MFA Enabled';
      case 'mfa_disable':
        return 'MFA Disabled';
      case 'consent_grant':
        return 'Consent Granted';
      case 'consent_revoke':
        return 'Consent Revoked';
      case 'session_revoke':
        return 'Session Revoked';
      case 'user_suspend':
        return 'User Suspended';
      case 'user_activate':
        return 'User Activated';
      case 'client_create':
        return 'Client Created';
      case 'client_update':
        return 'Client Updated';
      case 'client_delete':
        return 'Client Deleted';
      default:
        return action.replaceAll('_', ' ').toUpperCase();
    }
  }

  String get actorDisplay => actorEmail ?? actorId ?? 'System';

  String get targetDisplay => targetLabel ?? targetId ?? targetType ?? '-';
}
