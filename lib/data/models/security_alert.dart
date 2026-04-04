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
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'unknown',
      title: json['title']?.toString() ?? 'Alert',
      description: json['description']?.toString() ?? '',
      severity: _parseSeverity(json['severity']?.toString()),
      userId: json['user_id']?.toString(),
      userEmail: json['user_email']?.toString(),
      ipAddress: json['ip_address']?.toString(),
      region: json['region']?.toString(),
      metadata: json['metadata'] as Map<String, dynamic>?,
      resolved: json['resolved'] == true || json['resolved'] == 1 || json['resolved'] == '1',
      resolvedAt: json['resolved_at'] != null
          ? DateTime.tryParse(json['resolved_at'].toString())
          : null,
      resolvedBy: json['resolved_by']?.toString(),
      createdAt: json['created_at'] != null 
          ? (DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()) 
          : DateTime.now(),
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
