import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:unipal/src/app.dart';
import 'package:unipal/src/session.dart';
import 'package:unipal_api/unipal_api.dart';

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json; charset=utf-8'});

String _day(int offset) => DateTime.now().add(Duration(days: offset)).toIso8601String().substring(0, 10);

Map<String, Object?> _lead() => {
  'id': 'l1',
  'reference': 'LED-AR-26-0001',
  'stage': 'contacted',
  'source': 'website',
  'contact_name': 'عمر',
  'organization_name': 'شركة الأفق',
  'phone': '+971501234567',
  'probability': 10,
  'services': ['vat'],
  'days_since_last_contact': 9,
  'next_action': 'إرسال العرض',
  'next_follow_up_on': _day(-2),
  'days_in_stage': 4,
  'owner': {'id': 'u1', 'name': 'سارة', 'email': 'sara@unipal.group'},
  'activities': [
    {'id': 'a1', 'type': 'call', 'outcome': 'positive', 'occurred_at': '2026-12-01T09:00:00Z'},
  ],
};

/// A fake API: a BD of UniPal Tax with one overdue lead, and a newer build published.
MockClient _fakeApi(List<http.Request> seen) => MockClient((request) async {
  seen.add(request);
  final path = request.url.path;
  if (path == '/v1/auth/token') {
    final body = jsonDecode(request.body) as Map;
    if (body['password'] != 'right') {
      return _json({
        'message': 'Invalid',
        'errors': {
          'email': ['wrong'],
        },
      }, 422);
    }
    return _json({
      'token': 't',
      'user': {'id': 'u1', 'name': 'سارة', 'email': 'sara@unipal.group'},
    });
  }
  if (path == '/v1/me') {
    return _json({
      'user': {'id': 'u1', 'name': 'سارة', 'email': 'sara@unipal.group'},
      'companies': [
        {
          'id': 'g',
          'slug': 'group',
          'name': 'UniPal Group',
          'name_ar': 'مجموعة يونيبال',
          'is_parent': true,
          'abilities': <String>[],
        },
        {
          'id': 'c',
          'slug': 'tax',
          'name': 'UniPal Tax',
          'name_ar': 'يونيبال للضرائب',
          'is_parent': false,
          'role': 'member',
          'abilities': ['crm.view', 'crm.manage'],
        },
      ],
    });
  }
  if (path == '/v1/apps/android/latest') {
    return _json({
      'data': {'version': '1.1.0', 'build_number': 9, 'size': 1000, 'download_url': 'https://api.test/dl'},
    });
  }
  if (path == '/v1/companies/tax/pipeline') {
    return _json({
      'stages': [],
      'total_leads': 350,
      'open_leads': 296,
      'won_leads': 3,
      'weighted_forecast': 7500,
      'follow_ups_due': 12,
      'stale_14': 40,
    });
  }
  if (path == '/v1/companies/tax/leads') {
    return _json({
      'data': [_lead()],
      'meta': {'current_page': 1, 'last_page': 1, 'total': 1},
    });
  }
  if (path == '/v1/companies/tax/leads/l1' && request.method == 'GET') return _json({'data': _lead()});
  if (path == '/v1/companies/tax/leads/l1/activities') return _json({'data': {}}, 201);
  return _json({'message': 'Not found'}, 404);
});

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'UniPal',
      packageName: 'group.unipal.unipal',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  Future<(SessionController, List<http.Request>)> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final seen = <http.Request>[];
    final session = SessionController(
      api: UnipalApi(baseUrl: 'https://api.test', httpClient: _fakeApi(seen)),
    );
    await tester.pumpWidget(UnipalApp(session: session));
    await tester.pumpAndSettle();
    return (session, seen);
  }

  Future<void> signIn(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).at(0), 'sara@unipal.group');
    await tester.enterText(find.byType(TextField).at(1), 'right');
    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();
  }

  testWidgets('signs in to the sales company and shows the day: numbers, my due follow-ups, the update', (
    tester,
  ) async {
    final (session, _) = await start(tester);
    expect(find.text('أهلاً بعودتك'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'sara@unipal.group');
    await tester.enterText(find.byType(TextField).at(1), 'wrong');
    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();
    expect(find.text('البريد أو كلمة المرور غير صحيحة.'), findsOneWidget);

    await signIn(tester);

    expect(session.company?.slug, 'tax');
    expect(find.text('سارة'), findsWidgets);
    expect(find.text('عندك 1 متابعة مستحقة اليوم.'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('شركة الأفق'), findsOneWidget);
    expect(find.text('متأخر 2 يوم'), findsOneWidget);
    expect(find.text('نسخة جديدة متاحة: 1.1.0'), findsOneWidget);
  });

  testWidgets('logs a WhatsApp contact with the next step and follow-up date', (tester) async {
    final (_, seen) = await start(tester);
    await signIn(tester);

    await tester.tap(find.text('شركة الأفق'));
    await tester.pumpAndSettle();
    expect(find.text('إرسال العرض'), findsOneWidget);
    expect(find.text('سجل التواصل'), findsOneWidget);

    await tester.tap(find.text('تسجيل تواصل'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'الخطوة التالية'), 'اتصال يوم الأحد');
    await tester.tap(find.widgetWithText(ChoiceChip, 'غداً'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'إيجابي'));
    await tester.ensureVisible(find.text('حفظ'));
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    final post = seen.lastWhere((r) => r.method == 'POST' && r.url.path.endsWith('/activities'));
    expect(jsonDecode(post.body), {
      'type': 'whatsapp',
      'outcome': 'positive',
      'next_step': 'اتصال يوم الأحد',
      'next_follow_up_on': _day(1),
    });
    expect(find.text('تم تسجيل التواصل'), findsOneWidget);
  });

  testWidgets('switches the whole app to English and keeps the choice', (tester) async {
    final (session, _) = await start(tester);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'sara@unipal.group');
    await tester.enterText(find.byType(TextField).at(1), 'right');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('You have 1 follow-up due today.'), findsOneWidget);
    expect(find.text('2 d overdue'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('Today').first)), TextDirection.ltr);

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('المزيد'), findsWidgets);
    expect(session.language, 'ar');
    expect(await const FlutterSecureStorage().read(key: 'unipal.language'), 'ar');
  });
}
