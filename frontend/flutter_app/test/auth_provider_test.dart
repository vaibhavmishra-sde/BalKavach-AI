import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:balkavach/providers/auth_provider.dart';
import 'package:balkavach/services/api_service.dart';

void main() {
  test('login stores the backend session and notifies listeners', () async {
    final client = MockClient((request) async => http.Response(
          jsonEncode({
            'access_token': 'signed-token',
            'token_type': 'bearer',
            'user': {
              'id': 7,
              'email': 'guardian@example.com',
              'is_active': true,
            },
          }),
          200,
        ));
    final provider = AuthProvider(
      api: ApiService(client: client, baseUrl: 'http://test.local/api/v1'),
    );
    var notifications = 0;
    provider.addListener(() => notifications++);

    await provider.login('guardian@example.com', 'password123');

    expect(provider.isAuthenticated, isTrue);
    expect(provider.token, 'signed-token');
    expect(provider.user?.uid, '7');
    expect(provider.user?.email, 'guardian@example.com');
    expect(notifications, greaterThanOrEqualTo(2));
  });
}
