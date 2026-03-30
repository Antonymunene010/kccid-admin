enum AlertSeverity { low, medium, high, critical }

class SecurityAlert {
  final String id;
  final String type;
  final String title;
  final String description;
  final AlertSeverity severity;
  final String? userId;
  final String? userEmail;
  final String? ipAddress;
  final String? region;
  final Map<String, dynamic>? metadata;
  final bool resolved;
  final DateTime? resolvedAt;
  final String? resolvedBy;
  final DateTime createdAt;

  SecurityAlert({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.severity,
    this.userId,
    this.userEmail,
    this.ipAddress,
    this.region,
    this.metadata,
    required this.resolved,
    this.resolvedAt,
    this.resolvedBy,
    required this.createdAt,
  });

  factory SecurityAlert.fromJson(Map<String, dynamic> json) {
    return SecurityAlert(
      id: json['id'] as String,
      type: json['type'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      severity: _parseSeverity(json['severity'] as String?),
      userId: json['user_id'] as String?,
      userEmail: json['user_email'] as String?,
      ipAddress: json['ip_address'] as String?,
      region: json['region'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      resolved: json['resolved'] as bool? ?? false,
      resolvedAt: json['resolved_at'] != null
          ? DateTime.parse(json['resolved_at'] as String)
          : null,
      resolvedBy: json['resolved_by'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  static AlertSeverity _parseSeverity(String? value) {
    switch (value) {
      case 'low':
        return AlertSeverity.low;
      case 'medium':
        return AlertSeverity.medium;
      case 'high':
        return AlertSeverity.high;
      case 'critical':
        return AlertSeverity.critical;
      default:
        return AlertSeverity.medium;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'description': description,
      'severity': severity.name,
      'user_id': userId,
      'user_email': userEmail,
      'ip_address': ipAddress,
      'region': region,
      'metadata': metadata,
      'resolved': resolved,
      'resolved_at': resolvedAt?.toIso8601String(),
      'resolved_by': resolvedBy,
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get severityLabel {
    switch (severity) {
      case AlertSeverity.low:
        return 'Low';
      case AlertSeverity.medium:
        return 'Medium';
      case AlertSeverity.high:
        return 'High';
      case AlertSeverity.critical:
        return 'Critical';
    }
  }

  String get typeLabel {
    switch (type) {
      case 'brute_force':
        return 'Brute Force Attack';
      case 'suspicious_ip':
        return 'Suspicious IP';
      case 'unusual_location':
        return 'Unusual Location';
      case 'multiple_failures':
        return 'Multiple Login Failures';
      case 'account_lockout':
        return 'Account Lockout';
      case 'new_device':
        return 'New Device Login';
      case 'api_abuse':
        return 'API Abuse';
      default:
        return type.replaceAll('_', ' ').toUpperCase();
    }
  }
}
