import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/tickets/screens/seat_selection_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  Future<void> abrir(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SeatSelectionScreen(movieTitle: 'Filme X')),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('starts with the advance button disabled and 48 seats', (tester) async {
    await abrir(tester);

    expect(find.text('TELA DO CINEMA'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('seat_H6')),
      200,
      scrollable: find.byType(Scrollable),
    );
    expect(find.byKey(const Key('seat_H6')), findsOneWidget);
    final button = tester.widget<ElevatedButton>(
      find.byKey(const Key('advance_button')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('occupied seats cannot be selected', (tester) async {
    await abrir(tester);

    await tester.tap(find.byKey(const Key('seat_A3')));
    await tester.pump();

    expect(find.textContaining('Assentos:'), findsNothing);
    final button = tester.widget<ElevatedButton>(
      find.byKey(const Key('advance_button')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('a purchased seat is already blocked', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'meus_ingressos': <String>[
        '{"id":"1","movieTitle":"Filme X","seat":"B4","date":"2026-01-01T10:00:00.000Z"}',
      ],
    });
    await abrir(tester);

    await tester.tap(find.byKey(const Key('seat_B4')));
    await tester.pump();

    expect(find.textContaining('Assentos:'), findsNothing);
  });

  testWidgets('selects several seats and opens the combos screen', (tester) async {
    await abrir(tester);

    await tester.tap(find.byKey(const Key('seat_A1')));
    await tester.tap(find.byKey(const Key('seat_A2')));
    await tester.pump();

    expect(find.textContaining('A1'), findsWidgets);
    expect(find.textContaining('A2'), findsWidgets);
    final button = tester.widget<ElevatedButton>(
      find.byKey(const Key('advance_button')),
    );
    expect(button.onPressed, isNotNull);

    await tester.tap(find.byKey(const Key('advance_button')));
    await tester.pumpAndSettle();

    expect(find.text('Combos e Bebidas'), findsOneWidget);
    expect(find.textContaining('2 ingresso(s)'), findsOneWidget);
  });
}
