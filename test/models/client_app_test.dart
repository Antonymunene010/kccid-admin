import 'package:flutter_test/flutter_test.dart';
import 'package:kccid_dashboard/data/models/client_app.dart';

void main() {
  group('ClientApp', () {
    test('fromJson creates ClientApp correctly', () {
      final json = {
        'id': 'client-123',
        'name': 'Test App',
        'client_id': 'test-client-id',
        'description': 'A test application',
        'redirect_uris': ['https://app.com/callback'],
        'scopes': ['openid', 'profile', 'email'],
        'status': 'active',
        'environment': 'production',
        'active_users': 1000,
        'auth_requests_today': 500,
        'failure_rate': 2.5,
        'last_used_at': '2024-01-15T10:30:00Z',
        'created_at': '2024-01-01T00:00:00Z',
        'updated_at': '2024-01-15T10:30:00Z',
      };

      final client = ClientApp.fromJson(json);

      expect(client.id, 'client-123');
      expect(client.name, 'Test App');
      expect(client.clientId, 'test-client-id');
      expect(client.description, 'A test application');
      expect(client.redirectUris, ['https://app.com/callback']);
      expect(client.scopes, ['openid', 'profile', 'email']);
      expect(client.status, 'active');
      expect(client.environment, 'production');
      expect(client.activeUsers, 1000);
      expect(client.authRequestsToday, 500);
      expect(client.failureRate, 2.5);
    });

    test('toJson serializes ClientApp correctly', () {
      final client = ClientApp(
        id: 'client-123',
        name: 'Test App',
        clientId: 'test-client-id',
        status: 'active',
        environment: 'production',
        createdAt: DateTime.parse('2024-01-01T00:00:00Z'),
        updatedAt: DateTime.parse('2024-01-01T00:00:00Z'),
      );

      final json = client.toJson();

      expect(json['id'], 'client-123');
      expect(json['name'], 'Test App');
      expect(json['client_id'], 'test-client-id');
    });

    test('statusLabel returns correct labels', () {
      final activeClient = ClientApp(
        id: '1',
        name: 'Active',
        clientId: 'c1',
        status: 'active',
        environment: 'production',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final inactiveClient = ClientApp(
        id: '2',
        name: 'Inactive',
        clientId: 'c2',
        status: 'inactive',
        environment: 'production',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final suspendedClient = ClientApp(
        id: '3',
        name: 'Suspended',
        clientId: 'c3',
        status: 'suspended',
        environment: 'production',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(activeClient.statusLabel, 'Active');
      expect(inactiveClient.statusLabel, 'Inactive');
      expect(suspendedClient.statusLabel, 'Suspended');
    });

    test('environmentLabel returns correct labels', () {
      final prodClient = ClientApp(
        id: '1',
        name: 'Prod',
        clientId: 'c1',
        status: 'active',
        environment: 'production',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final stagingClient = ClientApp(
        id: '2',
        name: 'Staging',
        clientId: 'c2',
        status: 'active',
        environment: 'staging',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final devClient = ClientApp(
        id: '3',
        name: 'Dev',
        clientId: 'c3',
        status: 'active',
        environment: 'development',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(prodClient.environmentLabel, 'Production');
      expect(stagingClient.environmentLabel, 'Staging');
      expect(devClient.environmentLabel, 'Development');
    });
  });
}
