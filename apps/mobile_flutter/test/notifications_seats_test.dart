import 'package:biletflow_mobile/core/api.dart';
import 'package:biletflow_mobile/l10n/app_localizations.dart';
import 'package:biletflow_mobile/screens/checkout.dart';
import 'package:biletflow_mobile/screens/notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

Widget localized(Widget home) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void main() {
  testWidgets('a purchase notification opens its order and is marked read', (tester) async {
    var marked = false;
    final api = ApiClient(
      'https://example.test',
      client: MockClient((request) async {
        if (request.method == 'POST') {
          expect(request.url.path, '/api/notifications/note-1/read');
          marked = true;
          return http.Response('{"id":"note-1","readAt":"2026-11-28T00:00:00.000Z"}', 200);
        }
        if (request.url.path == '/api/orders/order-1') {
          return http.Response(
            '{"order":{"id":"order-1","reference":"BF-1","status":"PAID","totalKzt":8000,"tickets":[]}}',
            200,
          );
        }
        return http.Response(
          '''
          {"notifications":[{"id":"note-1","type":"ORDER_CONFIRMATION","subject":"Order confirmed","body":"BF-1 is paid","readAt":null,"createdAt":"2026-11-28T00:00:00.000Z","payload":{"orderId":"order-1"}}]}
          ''',
          200,
        );
      }),
    );
    addTearDown(api.close);

    await tester.pumpWidget(localized(NotificationsScreen(api: api)));
    await tester.pumpAndSettle();
    expect(find.text('No notifications'), findsNothing);
    await tester.tap(find.text('Order confirmed'));
    await tester.pumpAndSettle();

    expect(marked, isTrue);
    expect(find.text('BF-1'), findsOneWidget);
  });

  testWidgets('a taken assigned seat stays on checkout with a clear error', (tester) async {
    final api = ApiClient(
      'https://example.test',
      client: MockClient((request) async {
        expect(request.url.path, '/api/orders');
        return http.Response('{"error":{"code":"SOLD_OUT"}}', 409);
      }),
    );
    addTearDown(api.close);

    await tester.pumpWidget(
      localized(
        CheckoutScreen(
          api: api,
          eventId: 'event-1',
          eventTitle: 'Jazz',
          lines: const [
            CheckoutLine(
              ticketTypeId: 'ga',
              name: 'Seat',
              priceKzt: 8000,
              quantity: 1,
              seatIds: ['seat-1'],
              seatLabels: ['Stalls A 1'],
            ),
          ],
          initialName: 'Aida',
          initialEmail: 'aida@example.test',
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Place order'));
    await tester.pumpAndSettle();
    expect(find.text('Those seats were just taken. Choose again.'), findsOneWidget);
  });
}
