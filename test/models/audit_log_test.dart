import 'package:flutter_test/flutter_test.dart';
import 'package:kccid_dashboard/data/models/audit_log.dart';

void main() {
  group('AuditLog', () {
    test('fromJson creates AuditLog correctly', () {
      final json = {
        'id': 'log-123',
        'action': 'login',
        'actor_id': 'user-123',
        'actor_email': 'user@example.com',
        'target_type': 'user',
        'target_id': 'user-456',
        'client_id': 'client-123',
        'ip_address': '192.168.1.1',
        'user_agent': 'Mozilla/5.0',
        'region': 'US',
        'success': true,
        'created_at': '2024-01-15T10:30:00Z',
      };

      final log = AuditLog.fromJson(json);

      expect(log.id, 'log-123');
      expect(log.action, 'login');
      expect(log.actorId, 'user-123');
      expect(log.actorEmail, 'user@example.com');
      expect(log.targetType, 'user');
      expect(log.targetId, 'user-456');
      expect(log.clientId, 'client-123');
      expect(log.ipAddress, '192.168.1.1');
      expect(log.success, true);
    });

    test('toJson serializes AuditLog correctly', () {
      final log = AuditLog(
        id: 'log-123',
        action: 'login',
        actorId: 'user-123',
        success: true,
        createdAt: DateTime.parse('2024-01-15T10:30:00Z'),
      );

      final json = log.toJson();

      expect(json['id'], 'log-123');
      expect(json['action'], 'login');
      expect(json['actor_id'], 'user-123');
      expect(json['success'], true);
    });

    test('actionLabel returns correct labels', () {
      final loginLog = AuditLog(
        id: '1',
        action: 'login',
        success: true,
        createdAt: DateTime.now(),
      );

      final logoutLog = AuditLog(
        id: '2',
        action: 'logout',
        success: true,
        createdAt: DateTime.now(),
      );

      final registerLog = AuditLog(
        id: '3',
        action: 'register',
        success: true,
        createdAt: DateTime.now(),
      );

      final passwordResetLog = AuditLog(
        id: '4',
        action: 'password_reset',
        success: true,
        createdAt: DateTime.now(),
      );

      expect(loginLog.actionLabel, 'User Login');
      expect(logoutLog.actionLabel, 'User Logout');
      expect(registerLog.actionLabel, 'User Registration');
      expect(passwordResetLog.actionLabel, 'Password Reset');
    });

    test('actorDisplay returns email when available', () {
      final log = AuditLog(
        id: '1',
        action: 'login',
        actorId: 'user-123',
        actorEmail: 'user@example.com',
        success: true,
        createdAt: DateTime.now(),
      );

      expect(log.actorDisplay, 'user@example.com');
    });

    test('actorDisplay returns actorId when email is null', () {
      final log = AuditLog(
        id: '1',
        action: 'login',
        actorId: 'user-123',
        success: true,
        createdAt: DateTime.now(),
      );

      expect(log.actorDisplay, 'user-123');
    });

    test('actorDisplay returns System when both are null', () {
      final log = AuditLog(
        id: '1',
        action: 'system_event',
        success: true,
        createdAt: DateTime.now(),
      );

      expect(log.actorDisplay, 'System');
    });
  });
}
