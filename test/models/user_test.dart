import 'package:flutter_test/flutter_test.dart';
import 'package:kccid_dashboard/data/models/user.dart';

void main() {
  group('User', () {
    test('fromJson creates User correctly', () {
      final json = {
        'id': 'user-123',
        'email': 'test@example.com',
        'phone': '+1234567890',
        'name': 'Test User',
        'status': 'active',
        'email_verified': true,
        'phone_verified': false,
        'mfa_enabled': true,
        'last_login_at': '2024-01-15T10:30:00Z',
        'created_at': '2024-01-01T00:00:00Z',
        'updated_at': '2024-01-15T10:30:00Z',
        'roles': ['user', 'admin'],
        'identities': [
          {
            'id': 'identity-1',
            'provider': 'email',
            'created_at': '2024-01-01T00:00:00Z',
          }
        ],
      };

      final user = User.fromJson(json);

      expect(user.id, 'user-123');
      expect(user.email, 'test@example.com');
      expect(user.phone, '+1234567890');
      expect(user.name, 'Test User');
      expect(user.status, 'active');
      expect(user.emailVerified, true);
      expect(user.phoneVerified, false);
      expect(user.mfaEnabled, true);
      expect(user.roles, ['user', 'admin']);
      expect(user.identities.length, 1);
    });

    test('toJson serializes User correctly', () {
      final user = User(
        id: 'user-123',
        email: 'test@example.com',
        name: 'Test User',
        status: 'active',
        emailVerified: true,
        phoneVerified: false,
        mfaEnabled: false,
        createdAt: DateTime.parse('2024-01-01T00:00:00Z'),
        updatedAt: DateTime.parse('2024-01-01T00:00:00Z'),
      );

      final json = user.toJson();

      expect(json['id'], 'user-123');
      expect(json['email'], 'test@example.com');
      expect(json['name'], 'Test User');
      expect(json['status'], 'active');
    });

    test('displayName returns name when available', () {
      final user = User(
        id: 'user-123',
        email: 'test@example.com',
        name: 'Test User',
        status: 'active',
        emailVerified: true,
        phoneVerified: false,
        mfaEnabled: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(user.displayName, 'Test User');
    });

    test('displayName returns email when name is null', () {
      final user = User(
        id: 'user-123',
        email: 'test@example.com',
        status: 'active',
        emailVerified: true,
        phoneVerified: false,
        mfaEnabled: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(user.displayName, 'test@example.com');
    });

    test('statusLabel returns correct labels', () {
      final activeUser = User(
        id: '1',
        status: 'active',
        emailVerified: false,
        phoneVerified: false,
        mfaEnabled: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final suspendedUser = User(
        id: '2',
        status: 'suspended',
        emailVerified: false,
        phoneVerified: false,
        mfaEnabled: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(activeUser.statusLabel, 'Active');
      expect(suspendedUser.statusLabel, 'Suspended');
    });
  });

  group('AuthIdentity', () {
    test('fromJson creates AuthIdentity correctly', () {
      final json = {
        'id': 'identity-123',
        'provider': 'google',
        'provider_user_id': 'google-user-id',
        'created_at': '2024-01-01T00:00:00Z',
      };

      final identity = AuthIdentity.fromJson(json);

      expect(identity.id, 'identity-123');
      expect(identity.provider, 'google');
      expect(identity.providerUserId, 'google-user-id');
    });

    test('providerLabel returns correct labels', () {
      final emailIdentity = AuthIdentity(
        id: '1',
        provider: 'email',
        createdAt: DateTime.now(),
      );

      final googleIdentity = AuthIdentity(
        id: '2',
        provider: 'google',
        createdAt: DateTime.now(),
      );

      final appleIdentity = AuthIdentity(
        id: '3',
        provider: 'apple',
        createdAt: DateTime.now(),
      );

      final shuyiIdentity = AuthIdentity(
        id: '4',
        provider: 'shuyi',
        createdAt: DateTime.now(),
      );

      expect(emailIdentity.providerLabel, 'Email/Password');
      expect(googleIdentity.providerLabel, 'Google');
      expect(appleIdentity.providerLabel, 'Apple');
      expect(shuyiIdentity.providerLabel, 'Shuyi (Legacy)');
    });
  });
}
