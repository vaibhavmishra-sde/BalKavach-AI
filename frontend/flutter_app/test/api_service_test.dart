import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:balkavach/services/api_service.dart';

void main() {
  test('login uses the versioned API and returns access token payload', () async {
    final client = MockClient((request) async {
      expect(request.url.toString(), 'http://test.local/api/v1/auth/login');
      expect(request.method, 'POST');
      expect(jsonDecode(request.body), {
        'email': 'guardian@example.com',
        'password': 'password123',
      });
      return http.Response(jsonEncode({'access_token': 'token', 'token_type': 'bearer'}), 200);
    });

    final result = await ApiService(client: client, baseUrl: 'http://test.local/api/v1')
        .login('guardian@example.com', 'password123');

    expect(result['access_token'], 'token');
  });

  test('surfaces FastAPI validation details', () async {
    final client = MockClient((_) async => http.Response(
          jsonEncode({'detail': 'Email is already registered'}),
          409,
        ));

    expect(
      () => ApiService(client: client, baseUrl: 'http://test.local/api/v1')
          .signup('guardian@example.com', 'password123', 'Guardian', 'parent'),
      throwsA(
        predicate<Object>((error) => error.toString().contains('Email is already registered')),
      ),
    );
  });
}
