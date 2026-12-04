import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tasc_travel/pages/home_page.dart';
import 'package:tasc_travel/services/place_api_service.dart';
import 'package:tasc_travel/widgets/destination_card.dart';

List<Map<String, Object>> destinations() => List.generate(
  8,
  (index) => {
    'id': index + 1,
    'name': index == 0 ? 'Hội An' : 'Destination ${index + 1}',
    'imageUrl': '/images/place-${index + 1}.jpg',
    'rating': 4.5,
  },
);

Future<void> showHome(
  WidgetTester tester,
  MockClient client, {
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final api = PlaceApiService(
    client: client,
    baseUri: Uri.parse('http://localhost:8080'),
  );
  addTearDown(api.close);
  await tester.pumpWidget(MaterialApp(home: HomePage(apiService: api)));
}

void main() {
  testWidgets(
    'loads API once, shows its data, and scrolls to the last destination',
    (tester) async {
      var calls = 0;
      await showHome(
        tester,
        MockClient((_) async {
          calls++;
          return http.Response.bytes(
            utf8.encode(jsonEncode(destinations())),
            200,
          );
        }),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(DestinationCard),
          matching: find.text('Hội An'),
        ),
        findsOneWidget,
      );
      expect(find.text('Popular Destinations'), findsOneWidget);
      await tester.drag(find.byType(GridView), const Offset(0, -650));
      await tester.pumpAndSettle();
      expect(find.text('Destination 8'), findsOneWidget);
      expect(calls, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'search filters API data and saved destinations respond to hearts',
    (tester) async {
      await showHome(
        tester,
        MockClient(
          (_) async =>
              http.Response.bytes(utf8.encode(jsonEncode(destinations())), 200),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Hội An');
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(DestinationCard),
          matching: find.text('Hội An'),
        ),
        findsOneWidget,
      );
      expect(find.text('Destination 2'), findsNothing);
      await tester.tap(find.byTooltip('Save Hội An'));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.favorite_rounded).last);
      await tester.pumpAndSettle();
      expect(find.text('Saved Destinations'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(DestinationCard),
          matching: find.text('Hội An'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Remove Hội An'));
      await tester.pumpAndSettle();
      expect(find.text('No destinations found'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'loading transitions to an error and retry loads fresh server data',
    (tester) async {
      var calls = 0;
      final firstRequest = Completer<http.Response>();
      await showHome(
        tester,
        MockClient((_) async {
          calls++;
          return calls == 1
              ? firstRequest.future
              : http.Response.bytes(
                  utf8.encode(jsonEncode(destinations())),
                  200,
                );
        }),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      firstRequest.complete(http.Response('Unavailable', 503));
      await tester.pumpAndSettle();
      expect(find.text('A little detour'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(DestinationCard),
          matching: find.text('Hội An'),
        ),
        findsOneWidget,
      );
      expect(calls, 2);
    },
  );

  testWidgets('empty API response displays the empty state', (tester) async {
    await showHome(tester, MockClient((_) async => http.Response('[]', 200)));
    await tester.pumpAndSettle();
    expect(find.text('No destinations yet'), findsOneWidget);
    expect(find.byType(GridView), findsNothing);
  });

  testWidgets('small phone remains usable with the keyboard open', (
    tester,
  ) async {
    await showHome(
      tester,
      MockClient(
        (_) async =>
            http.Response.bytes(utf8.encode(jsonEncode(destinations())), 200),
      ),
      size: const Size(320, 568),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
