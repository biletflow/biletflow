import 'dart:convert';

import 'package:biletflow_mobile/core/api.dart';
import 'package:biletflow_mobile/l10n/app_localizations.dart';
import 'package:biletflow_mobile/screens/event_detail.dart';
import 'package:biletflow_mobile/theme/biletflow_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final language in ['en', 'ru', 'kk']) {
    testWidgets('assigned ticket cards fit a narrow screen in $language', (tester) async {
      tester.view.physicalSize = const Size(320, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = ApiClient('https://example.test', client: MockClient((request) async {
        expect(request.url.path, '/api/events/impact-central');
        return http.Response(
          jsonEncode({
            'event': {
              'id': 'evt1',
              'title': 'Impact Central 2026: The ABCD Way',
              'status': 'PUBLISHED',
              'seatingMode': 'ASSIGNED',
              'paidSalesActive': true,
              'ticketTypes': [
                {'id': 'tt1', 'name': 'VIP', 'priceKzt': 15000, 'available': 36, 'maxPerOrder': 4},
              ],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }));
      addTearDown(api.close);
      await tester.pumpWidget(MaterialApp(
        theme: biletFlowTheme(),
        locale: Locale(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.3)),
          child: child!,
        ),
        home: EventDetailScreen(api: api, slug: 'impact-central'),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Impact Central 2026: The ABCD Way'), findsOneWidget);
      final button = find.text(switch (language) {
        'ru' => 'Выбрать места',
        'kk' => 'Орын таңдау',
        _ => 'Choose seats',
      });
      final title = find.text('VIP');
      expect(title, findsOneWidget);
      expect(button, findsOneWidget);
      expect(tester.getSize(title).width, greaterThan(150));
      expect(tester.getTopLeft(button).dy, greaterThan(tester.getBottomLeft(title).dy));
      expect(tester.takeException(), isNull);
    });
  }
}
