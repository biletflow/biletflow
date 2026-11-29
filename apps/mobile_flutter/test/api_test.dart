import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:biletflow_mobile/core/api.dart';

void main() {
  test('API sends bearer token and parses response', () async {
    final client = ApiClient('https://example.test', client: MockClient((request) async {
      expect(request.url.path, '/api/me');
      expect(request.headers['authorization'], 'Bearer test-token');
      return http.Response('{"user":{"role":"ORGANIZER"}}', 200);
    }));
    client.token = 'test-token';
    expect((await client.get('/api/me'))['user']['role'], 'ORGANIZER');
    client.close();
  });
  test('API rejects forbidden responses', () async {
    final client = ApiClient('https://example.test', client: MockClient((request) async => http.Response('{"error":{"code":"FORBIDDEN"}}', 403)));
    await expectLater(client.get('/api/me'), throwsA(isA<ApiException>().having((e) => e.status, 'status', 403)));
    client.close();
  });
  test('API merges new parameters with existing query parameters', () async {
    final client = ApiClient(
      'https://example.test',
      client: MockClient((request) async {
        expect(request.url.path, '/api/events');
        expect(request.url.queryParametersAll, {
          'tag': ['music', 'sport'],
          'q': ['A & B'],
        });
        return http.Response('{}', 200);
      }),
    );
    addTearDown(client.close);
    await client.get('/api/events?tag=music&tag=sport', query: {'q': 'A & B'});
  });

  test('API preserves UTF-8 event names without a charset header', () async {
    final client = ApiClient('https://example.test', client: MockClient((request) async =>
      http.Response.bytes(utf8.encode('{"title":"Қазақша / Русский"}'), 200,
        headers: {'content-type': 'application/json'})));
    addTearDown(client.close);
    expect((await client.get('/api/events'))['title'], 'Қазақша / Русский');
  });

  test('API rejects a successful HTML response', () async {
    final client = ApiClient('https://example.test', client: MockClient((request) async =>
      http.Response('<html>Proxy page</html>', 200)));
    addTearDown(client.close);
    await expectLater(client.get('/api/events'), throwsA(isA<ApiException>()));
  });

  test('API rejects external paths', () async {
    final client = ApiClient('https://example.test');
    await expectLater(client.get('//other.test/api/me'), throwsArgumentError);
    client.close();
  });
}
