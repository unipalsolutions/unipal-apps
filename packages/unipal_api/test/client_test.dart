import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:unipal_api/unipal_api.dart';

void main() {
  test('login stores the token and sends it on later calls', () async {
    final seen = <http.Request>[];
    final api = UnipalApi(
      baseUrl: 'https://api.test/',
      httpClient: MockClient((request) async {
        seen.add(request);
        if (request.url.path == '/v1/auth/token') {
          return http.Response(
            jsonEncode({
              'token': 't0k',
              'user': {'id': 'u1', 'name': 'Nour', 'email': 'n@u.g'},
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'user': {'id': 'u1', 'name': 'Nour', 'email': 'n@u.g'},
            'companies': [
              {
                'id': 'c1',
                'slug': 'tax',
                'name': 'UniPal Tax',
                'name_ar': 'يونيبال للضرائب',
                'is_parent': false,
                'role': 'manager',
                'abilities': ['crm.view'],
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );

    final login = await api.login('n@u.g', 'pw', deviceName: 'test');
    final me = await api.me();

    expect(login.token, 't0k');
    expect(seen.last.headers['Authorization'], 'Bearer t0k');
    expect(seen.last.url.toString(), 'https://api.test/v1/me');
    expect(me.companies.single.slug, 'tax');
    expect(me.companies.single.can('crm.view'), isTrue);
    expect(me.companies.single.can('crm.manage'), isFalse);
  });

  test('validation errors become an ApiException with field messages', () async {
    final api = UnipalApi(
      baseUrl: 'https://api.test',
      httpClient: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'message': 'Invalid',
            'errors': {
              'email': ['These credentials do not match our records.'],
            },
          }),
          422,
        ),
      ),
    );

    expect(
      () => api.login('x@y.z', 'bad', deviceName: 'test'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.status, 'status', 422)
            .having((e) => e.errors['email']?.single, 'email error', contains('credentials')),
      ),
    );
  });

  test('parses leads with decimal values sent as strings', () {
    final lead = Lead.fromJson({
      'id': 'l1',
      'reference': 'TAX-0001',
      'stage': 'proposal_sent',
      'source': 'website',
      'contact_name': 'Omar',
      'probability': 50,
      'proposal_value': '15000.00',
      'weighted_value': '7500.00',
      'next_follow_up_on': '2026-11-02',
    });

    expect(lead.proposalValue, 15000);
    expect(lead.weightedValue, 7500);
    expect(lead.nextFollowUpOn, DateTime(2026, 11, 2));
  });

  test('lists a page of leads with filters and sends a logged contact', () async {
    final seen = <http.Request>[];
    final api = UnipalApi(
      baseUrl: 'https://api.test',
      token: 't',
      httpClient: MockClient((request) async {
        seen.add(request);
        if (request.method == 'POST') return http.Response(jsonEncode({'data': {}}), 201);
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 'l1',
                'reference': 'LED-1',
                'stage': 'contacted',
                'source': 'website',
                'contact_name': 'Omar',
                'organization_name': 'Omar Trading',
                'probability': 10,
                'days_since_last_contact': 3,
                'ageing_status': 'active',
              },
            ],
            'meta': {'current_page': 1, 'last_page': 3, 'total': 120},
          }),
          200,
        );
      }),
    );

    final page = await api.leads('tax', ownerId: 'me', followUpDue: true, sort: 'follow_up');
    expect(seen.last.url.queryParameters, {'owner_id': 'me', 'follow_up_due': '1', 'sort': 'follow_up'});
    expect(page.total, 120);
    expect(page.hasMore, isTrue);
    expect(page.items.single.displayName, 'Omar Trading');
    expect(page.items.single.daysSinceLastContact, 3);

    await api.addActivity(
      'tax',
      'l1',
      type: 'whatsapp',
      nextStep: 'Send the offer',
      nextFollowUpOn: DateTime(2026, 12, 20),
    );
    expect(seen.last.url.path, '/v1/companies/tax/leads/l1/activities');
    expect(jsonDecode(seen.last.body), {
      'type': 'whatsapp',
      'next_step': 'Send the offer',
      'next_follow_up_on': '2026-12-20',
    });
  });

  test('latest release is null until one is published', () async {
    var published = false;
    final api = UnipalApi(
      baseUrl: 'https://api.test',
      httpClient: MockClient(
        (_) async => published
            ? http.Response(
                jsonEncode({
                  'data': {'version': '1.1.0', 'build_number': 4, 'size': 100, 'download_url': 'https://dl.test/a'},
                }),
                200,
              )
            : http.Response(jsonEncode({'message': 'No release'}), 404),
      ),
    );

    expect(await api.latestRelease('android'), isNull);
    published = true;
    expect((await api.latestRelease('android'))?.buildNumber, 4);
  });
}
